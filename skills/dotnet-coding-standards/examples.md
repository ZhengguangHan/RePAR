# .NET Coding Standards - Detailed Examples

This document provides comprehensive code examples demonstrating the patterns and standards from SKILL.md.

## Code Quality Principles in Action

### Readability First Examples

```csharp
// ✅ Excellent: Clear intent, readable flow
public async Task<Dictionary<int, int>> GetRoundsWithUndeletedBets(BatchType poolType, UserType userType)
{
    var result = new Dictionary<int, int>();
    var rounds = await GetProcessedRounds(poolType, userType);
    
    foreach (var round in rounds)
    {
        var bets = await GetBetsForRound(poolType, round, userType);
        if (bets.Count > 0)
        {
            result[round] = bets.Count;
        }
    }
    
    return result;
}

// ❌ Poor: Hard to read, unclear intent
public async Task<Dictionary<int, int>> GRWUB(BatchType pt, UserType ut)
{
    var r = new Dictionary<int, int>();
    var rds = ut == UserType.B2C ? await _jpr.OrderSummary.GetProcessedOrRejectedBatches(pt) : await _jpr2.OrderSummary.GetProcessedOrRejectedBatches(pt);
    foreach (var rd in rds) { var b = ut == UserType.B2C ? await _jpr.OrderBatch(pt).GetEventsByBatchAndDate([rd]) : await _jpr2.OrderBatch(pt).GetEventsByBatchAndDate([rd]); if (b.Count > 0) r[rd] = b.Count; }
    return r;
}

// ✅ Good: Self-documenting with clear variable names
var removedBetIds = batch.Select(poolBet => poolBet.BetId).ToList();
var numberOfBatches = (int)Math.Ceiling(bets.Count / (double)batchSize);

// ❌ Bad: Cryptic variable names
var ids = batch.Select(pb => pb.BetId).ToList();
var n = (int)Math.Ceiling(bets.Count / (double)bs);
```

### KISS (Keep It Simple) Examples

```csharp
// ✅ Simple: Direct conditional, easy to understand
public IOrderPaymentService GetOrderPaymentService(UserType userType)
{
    return userType == UserType.B2B ? orderB2BPaymentService : orderPaymentService;
}

// ❌ Over-complicated: Unnecessary abstraction layers
public IOrderPaymentService GetOrderPaymentService(UserType userType)
{
    var serviceLocator = _serviceLocatorFactory.CreateLocator(userType);
    var serviceDescriptor = serviceLocator.DescribeService<IOrderPaymentService>();
    var activationStrategy = _activationStrategyResolver.Resolve(serviceDescriptor);
    var serviceInstance = activationStrategy.Activate(_serviceProvider, serviceDescriptor);
    return serviceInstance as IOrderPaymentService 
        ?? throw new ServiceResolutionException("Failed to resolve IOrderPaymentService");
}

// ✅ Simple: Direct dictionary lookup with fallback
public IOrderBatchRepository OrderBatch(BatchType type)
{
    if (_orderBatchRepositories.TryGetValue(type, out var pool))
    {
        return pool;
    }
    
    _orderBatchRepositories[type] = CreateOrderBatchRepository(type);
    return _orderBatchRepositories[type];
}

// ❌ Over-engineered: Unnecessary caching strategy pattern
public IOrderBatchRepository OrderBatch(BatchType type)
{
    return _cacheStrategy
        .WithExpirationPolicy(ExpirationPolicy.Sliding, TimeSpan.FromHours(1))
        .WithEvictionPolicy(EvictionPolicy.LRU)
        .GetOrAdd(
            type, 
            () => _repositoryFactory
                .WithConfiguration(_configurationBuilder.Build(type))
                .WithConnectionPool(_poolManager.GetPool(type))
                .Create<IOrderBatchRepository>());
}
```

### DRY (Don't Repeat Yourself) Examples

```csharp
// ✅ Excellent: Handler eliminates repeated conditional logic
public class OrderPaymentServiceHandler(
    IOrderPaymentService orderPaymentService,
    IOrderB2BPaymentService orderB2BPaymentService) : IOrderPaymentServiceHandler
{
    public IOrderPaymentService GetOrderPaymentService(UserType userType)
    {
        return userType == UserType.B2B ? orderB2BPaymentService : orderPaymentService;
    }
}

// Usage throughout codebase - DRY!
await handler.GetOrderPaymentService(userType).Process(bets);
await handler.GetOrderPaymentService(userType).Validate(bets);
await handler.GetOrderPaymentService(userType).Archive(bets);

// ❌ Repeated: Same conditional everywhere
public async Task ProcessBets(UserType userType, List<Bet> bets)
{
    if (userType == UserType.B2B)
        await _orderB2BPaymentService.Process(bets);
    else
        await _orderPaymentService.Process(bets);
}

public async Task ValidateBets(UserType userType, List<Bet> bets)
{
    if (userType == UserType.B2B)
        await _orderB2BPaymentService.Validate(bets);
    else
        await _orderPaymentService.Validate(bets);
}

// ... repeated 10+ times across the codebase
```

```csharp
// ✅ Good: Extracted common batch processing logic
public async Task RemoveEventsFromBatch(BatchType pool, int round)
{
    await ProcessBetsInBatches(pool, round, async (batch) =>
    {
        var betIds = batch.Select(b => b.BetId).ToList();
        await _repo.OrderBatchHistory.InsertBets(batch);
        await _repo.OrderBatch(pool).RemoveBets(betIds);
        await _repo.OrderEvents.RemoveBets(betIds);
    });
}

public async Task RemoveB2BBetsFromPool(BatchType pool, int round)
{
    await ProcessB2BBetsInBatches(pool, round, async (batch) =>
    {
        var betIds = batch.Select(b => b.BetId).ToList();
        await _b2bRepo.OrderBatchHistory.InsertBets(batch);
        await _b2bRepo.OrderBatch(pool).RemoveBets(betIds);
        await _b2bRepo.OrderEvents.RemoveBets(betIds);
    });
}

private async Task ProcessBetsInBatches(BatchType pool, int round, Func<List<OrderItem>, Task> processFunc)
{
    const int batchSize = 400;
    List<OrderItem> bets;

    do
    {
        bets = await _repo.OrderBatch(pool).GetEventsByBatchAndDate([round]);
        if (bets.Count == 0) break;

        var numberOfBatches = (int)Math.Ceiling(bets.Count / (double)batchSize);
        
        for (var i = 0; i < numberOfBatches; i++)
        {
            var batch = bets.Skip(i * batchSize).Take(batchSize).ToList();
            await processFunc(batch);
            await Task.Delay(100);
        }
    } while (bets.Count > 0);
}

// ❌ Bad: Duplicated batch processing logic in both methods
// (20+ lines of identical code repeated)
```

### YAGNI (You Aren't Gonna Need It) Examples

```csharp
// ✅ Start simple - meets current needs
public class PaymentService(IOrderRepo orderRepo) : IPaymentService
{
    public async Task<List<OrderEvent>> GetOrderEvents(byte[] lastFetchTime)
    {
        return await orderRepo.OrderEvents.GetEventsByTimeStamp(lastFetchTime);
    }
}

// ✅ Add retry when failures actually occur (not before)
public class PaymentService(IOrderRepo orderRepo, ILogger<PaymentService> logger) : IPaymentService
{
    public async Task<List<OrderEvent>> GetOrderEvents(byte[] lastFetchTime)
    {
        return await RetryGetOrderEvents(lastFetchTime);
    }
    
    protected internal async Task<List<OrderEvent>> RetryGetOrderEvents(byte[] lastFetchTime)
    {
        var policy = Policy.Handle<Exception>()
            .WaitAndRetryAsync(2, _ => TimeSpan.FromMilliseconds(100));
        
        return await policy.ExecuteAsync(async () =>
            await orderRepo.OrderEvents.GetEventsByTimeStamp(lastFetchTime));
    }
}

// ❌ Bad: Building infrastructure we don't need yet
public class PaymentService(
    IOrderRepo orderRepo,
    IDistributedCache cache,
    ICircuitBreakerPolicy circuitBreaker,
    IHealthCheckService healthCheck,
    IFeatureToggleService featureToggles,
    IMetricsCollector metrics,
    IRequestContext requestContext) : IPaymentService
{
    public async Task<List<OrderEvent>> GetOrderEvents(
        byte[] lastFetchTime,
        BetFetchOptions options = null,
        CachingStrategy cachingStrategy = CachingStrategy.Default,
        CancellationToken cancellationToken = default)
    {
        if (!featureToggles.IsEnabled("BetFetching"))
        {
            throw new FeatureDisabledException("BetFetching");
        }
        
        using var operation = metrics.StartOperation("GetOrderEvents");
        
        var cacheKey = GenerateCacheKey(lastFetchTime, options);
        if (options?.EnableCaching ?? false)
        {
            var cached = await cache.GetAsync<List<OrderEvent>>(cacheKey, cancellationToken);
            if (cached != null)
            {
                metrics.IncrementCacheHit();
                return cached;
            }
        }
        
        try
        {
            var result = await circuitBreaker.ExecuteAsync(async () =>
            {
                healthCheck.RecordAttempt("BetFetching");
                return await orderRepo.OrderEvents.GetEventsByTimeStamp(lastFetchTime);
            });
            
            if (options?.EnableCaching ?? false)
            {
                await cache.SetAsync(cacheKey, result, GetCacheExpiration(cachingStrategy), cancellationToken);
            }
            
            return result;
        }
        catch (Exception ex)
        {
            healthCheck.RecordFailure("BetFetching", ex);
            throw;
        }
    }
    
    // ... 50 more lines of infrastructure code we don't need
}
```

### Refactoring Evolution (YAGNI in Practice)

```csharp
// Version 1: Simple start
public async Task<List<OrderEvent>> GetOrderEvents(byte[] lastFetchTime)
{
    return await _repo.OrderEvents.GetEventsByTimeStamp(lastFetchTime);
}

// Version 2: Add retry after observing failures
protected internal async Task<List<OrderEvent>> RetryGetOrderEvents(byte[] lastFetchTime, UserType userType)
{
    var policy = Policy.Handle<Exception>()
        .WaitAndRetryAsync(2, _ => TimeSpan.FromMilliseconds(100),
            (result, _, retryCount, _) =>
            {
                _logger.LogError("GetOrderEvents ({UserType}) Error: {Result}, RetryCount:{RetryCount}", 
                    userType, result, retryCount);
            });
    
    return await policy.ExecuteAsync(() => GetOrderEvents(lastFetchTime, userType));
}

// Version 3: Add notifications after observing retry exhaustion
protected internal async Task<List<OrderEvent>> RetryGetOrderEvents(byte[] lastFetchTime, UserType userType)
{
    var orderEvents = new List<OrderEvent>();
    var policy = Policy.Handle<Exception>()
        .WaitAndRetryAsync(2, _ => TimeSpan.FromMilliseconds(100),
            (result, _, retryCount, _) =>
            {
                _logger.LogError("GetOrderEvents ({UserType}) Error: {Result}, RetryCount:{RetryCount}", 
                    userType, result, retryCount);
            });
    
    try
    {
        await policy.ExecuteAsync(async () =>
        {
            orderEvents = await GetOrderEvents(lastFetchTime, userType);
        });
    }
    catch (Exception ex)
    {
        await _slackService.SendNotificationAsync(
            $"GetOrderEvents ({userType}) Error", ex.Message,
            new Dictionary<string, string> { { "lastFetchTimeStamp", lastFetchTime.ToHexString() } });
        _logger.LogError("{Message} , {StackTrace}", ex.Message, ex.StackTrace);
    }

    return orderEvents;
}

// Each version adds complexity only when needed, not before
```

## Service Implementation Examples

### Complete Service with Handler Pattern

```csharp
// IPaymentService.cs - Interface
namespace OrderEngine.Core.Services.Bets;

public interface IPaymentService
{
    Task<byte[]> ProcessRawBetsUpsertIntoPools(byte[] lastFetchTime, UserType userType = UserType.B2C);
    Task MoveOrderBatchToHistory();
    Task RemoveEventsFromBatch(BatchType pool, int round);
}

// PaymentService.cs - Implementation
using System.Runtime.CompilerServices;
using Microsoft.Extensions.Logging;
using Polly;

[assembly: InternalsVisibleTo("OrderEngine.UnitTests")]

namespace OrderEngine.Core.Services.Bets;

public class PaymentService(
    IOrderRepo orderRepo,
    ILogger<PaymentService> logger,
    INotificationProvider slackService,
    IOrderB2BRepo orderB2BRepo,
    IOrderPaymentServiceHandler orderPaymentServiceHandler) : IPaymentService
{
    public async Task<byte[]> ProcessRawBetsUpsertIntoPools(byte[] lastFetchTime, UserType userType = UserType.B2C)
    {
        var orderEvents = await RetryGetOrderEvents(lastFetchTime, userType);
        if (orderEvents.Count <= 0) return lastFetchTime;
        
        logger.LogInformation("GetOrderEvents {UserType} timestamp: {TimeStamp}, bets: {RawBets}", 
            userType, lastFetchTime.ToHexString(), orderEvents.SerializeJson());
        
        await orderPaymentServiceHandler.GetOrderPaymentService(userType).Process(orderEvents);
        return orderEvents.Last().Tstamp;
    }

    protected internal async Task<List<OrderEvent>> RetryGetOrderEvents(
        byte[] lastFetchTime, UserType userType = UserType.B2C)
    {
        var orderEvents = new List<OrderEvent>();
        var policy = Policy.Handle<Exception>()
            .WaitAndRetryAsync(2, _ => TimeSpan.FromMilliseconds(100),
                (result, _, retryCount, _) =>
                {
                    logger.LogError("GetOrderEvents ({UserType}) Error: {Result}, RetryCount:{RetryCount}", 
                        userType, result, retryCount);
                });
        
        try
        {
            await policy.ExecuteAsync(async () =>
            {
                orderEvents = userType == UserType.B2B
                    ? await GetSportsB2bRawBets(lastFetchTime)
                    : await GetOrderEvents(lastFetchTime);
            });
        }
        catch (Exception ex)
        {
            await slackService.SendNotificationAsync(
                $"GetOrderEvents ({userType}) Error", ex.Message,
                new Dictionary<string, string> { { "lastFetchTimeStamp", lastFetchTime.ToHexString() } });
            logger.LogError("{Message} , {StackTrace}", ex.Message, ex.StackTrace);
        }

        return orderEvents;
    }

    public async Task MoveOrderBatchToHistory()
    {
        var pools = [BatchType.Mini, BatchType.Minor, BatchType.Major, BatchType.Mega];
        foreach (var pool in pools)
        {
            var rounds = await orderRepo.OrderSummary.GetProcessedOrRejectedBatches(pool);
            foreach (var round in rounds)
            {
                await RemoveEventsFromBatch(pool, round);
            }
        }
    }

    public async Task RemoveEventsFromBatch(BatchType pool, int round)
    {
        const int batchSize = 400;
        List<OrderItem> bets;

        do
        {
            bets = await orderRepo.OrderBatch(pool).GetEventsByBatchAndDate(new List<int> { round });
            if (bets.Count == 0) break;

            var numberOfBatches = (int)Math.Ceiling(bets.Count / (double)batchSize);
            
            for (var i = 0; i < numberOfBatches; i++)
            {
                var batch = bets.Skip(i * batchSize).Take(batchSize).ToList();
                var removedBetIds = batch.Select(poolBet => poolBet.BetId).ToList();
                
                logger.LogInformation("Moving {Count} bets to history for Pool {Pool} round {Round}.", 
                    batch.Count, pool, round);
                
                await orderRepo.OrderBatchHistory.InsertBets(batch);
                await orderRepo.OrderBatch(pool).RemoveBets(removedBetIds);
                await orderRepo.OrderEvents.RemoveBets(removedBetIds);
                await Task.Delay(100); // Rate limiting
            }
        } while (bets.Count > 0);
    }
}
```

## Repository Pattern Examples

### Aggregate Repository with Factory Method

```csharp
// IOrderRepo.cs
namespace OrderEngine.Core.Repositories;

public interface IOrderRepo
{
    IOrderBatchRepository OrderBatch(BatchType type);
    IOrderEventsRepository OrderEvents { get; }
    ICurrentBatchRepository CurrentBatch { get; }
    IOrderSummaryRepository OrderSummary { get; }
    IOrderBatchConfigRepository OrderBatchConfig { get; }
    IOrderBatchHistoryRepository OrderBatchHistory { get; }
}

// OrderRepo.cs
using Acme.Data.MongoDB;

namespace OrderEngine.Core.Repositories;

public class OrderRepo : IOrderRepo
{
    private readonly Dictionary<BatchType, IOrderBatchRepository> _orderBatchRepositories;
    private readonly MongoDatabaseService _service;
    
    public IOrderEventsRepository OrderEvents { get; }
    public ICurrentBatchRepository CurrentBatch { get; }
    public IOrderSummaryRepository OrderSummary { get; }
    public IOrderBatchConfigRepository OrderBatchConfig { get; }
    public IOrderBatchHistoryRepository OrderBatchHistory { get; }

    public OrderRepo(MongoDatabaseService service)
    {
        _service = service;
        _orderBatchRepositories = new Dictionary<BatchType, IOrderBatchRepository>
        {
            { BatchType.Mini, new OrderBatchRepository(_service.GetClient(DbRole.OrderDB).GetDatabase("OrderDB"), BatchType.Mini) },
            { BatchType.Major, new OrderBatchRepository(_service.GetClient(DbRole.OrderDB).GetDatabase("OrderDB"), BatchType.Major) },
            { BatchType.Mega, new OrderBatchRepository(_service.GetClient(DbRole.OrderDB).GetDatabase("OrderDB"), BatchType.Mega) },
            { BatchType.Minor, new OrderBatchRepository(_service.GetClient(DbRole.OrderDB).GetDatabase("OrderDB"), BatchType.Minor) }
        };

        var db = service.GetClient(DbRole.OrderDB).GetDatabase("OrderDB");
        OrderEvents = new OrderEventsRepository(db);
        CurrentBatch = new CurrentBatchRepository(db);
        OrderSummary = new OrderSummaryRepository(db);
        OrderBatchConfig = new OrderBatchConfigRepository(db);
        OrderBatchHistory = new OrderBatchHistoryRepository(db);
    }

    // Factory method for dynamic pool selection
    public IOrderBatchRepository OrderBatch(BatchType type)
    {
        if (_orderBatchRepositories.TryGetValue(type, out var pool))
        {
            return pool;
        }

        _orderBatchRepositories[type] = new OrderBatchRepository(
            _service.GetClient(DbRole.OrderDB).GetDatabase("OrderDB"), type);
        return _orderBatchRepositories[type];
    }
}
```

## Handler Pattern Examples

### Strategy Handler Implementation

```csharp
// IOrderPaymentServiceHandler.cs
namespace OrderEngine.Core.Services.JackpotBets.Handler;

public interface IOrderPaymentServiceHandler
{
    IOrderPaymentService GetOrderPaymentService(UserType userType);
}

// OrderPaymentServiceHandler.cs
namespace OrderEngine.Core.Services.JackpotBets.Handler;

public class OrderPaymentServiceHandler(
    IOrderPaymentService orderPaymentService,
    IOrderB2BPaymentService orderB2BPaymentService) : IOrderPaymentServiceHandler
{
    public IOrderPaymentService GetOrderPaymentService(UserType userType)
    {
        return userType == UserType.B2B 
            ? orderB2BPaymentService 
            : orderPaymentService;
    }
}

// Usage in consumer service
public class PaymentService(IOrderPaymentServiceHandler handler) : IPaymentService
{
    public async Task ProcessBets(UserType userType, List<OrderEvent> bets)
    {
        var betService = handler.GetOrderPaymentService(userType);
        await betService.Process(bets);
    }
}
```

### Round Handler with Multiple Implementations

```csharp
// IRoundHandler.cs
namespace OrderEngine.Core.Services.CurrentBatch.Handler;

public interface IRoundHandler
{
    IRoundService GetRoundService(UserType userType);
}

// RoundHandler.cs
public class RoundHandler(
    IRoundService roundService,
    IB2BRoundService b2BRoundService) : IRoundHandler
{
    public IRoundService GetRoundService(UserType userType)
    {
        return userType == UserType.B2B 
            ? b2BRoundService 
            : roundService;
    }
}
```

## Testing Examples

### Complete Unit Test Suite

```csharp
using FluentAssertions;
using NSubstitute;
using NUnit.Framework;

namespace OrderEngine.UnitTests.Services;

[TestFixture]
public class PaymentServiceTest
{
    private IOrderRepo _orderRepo;
    private IOrderB2BRepo _orderB2BRepo;
    private ILogger<PaymentService> _logger;
    private INotificationProvider _notificationProvider;
    private IOrderPaymentServiceHandler _orderPaymentServiceHandler;
    private IOrderPaymentService _orderPaymentService;
    private PaymentService _target;
    
    [SetUp]
    public void SetUp()
    {
        _orderRepo = Substitute.For<IOrderRepo>();
        _orderB2BRepo = Substitute.For<IOrderB2BRepo>();
        _orderPaymentService = Substitute.For<IOrderPaymentService>();
        _logger = Substitute.For<ILogger<PaymentService>>();
        _notificationProvider = Substitute.For<INotificationProvider>();
        _orderPaymentServiceHandler = Substitute.For<IOrderPaymentServiceHandler>();
        
        _orderPaymentServiceHandler.GetOrderPaymentService(UserType.B2C).Returns(_orderPaymentService);
        
        _target = new PaymentService(
            _orderRepo, 
            _logger, 
            _notificationProvider, 
            _orderB2BRepo,
            _orderPaymentServiceHandler);
    }
    
    [Test]
    public async Task MoveOrderBatchToHistory_Success()
    {
        // Arrange
        _orderRepo.OrderSummary.GetProcessedOrRejectedBatches(Arg.Any<BatchType>())
            .Returns([1, 2]);
        _orderRepo.OrderBatch(BatchType.Mini)
            .GetEventsByBatchAndDate(Arg.Any<List<int>>())
            .Returns(
                Task.FromResult(new List<OrderItem> { new() { BetId = 123, Round = 1 } }), 
                Task.FromResult(new List<OrderItem>()));
        
        // Act
        await _target.MoveOrderBatchToHistory();
        
        // Assert
        await _orderRepo.OrderBatchHistory
            .Received(2)
            .InsertBets(Arg.Is<List<OrderItem>>(l => l.Count == 1));
        await _orderRepo.OrderBatch(BatchType.Mini)
            .Received(2)
            .RemoveBets(Arg.Is<List<long>>(i => i.Count == 1));
    }
    
    [Test]
    public async Task Should_Retry_WhenGetOrderEventsError()
    {
        // Arrange
        _orderRepo.OrderEvents.GetEventsByTimeStamp(Arg.Any<byte[]>())
            .Returns(
                x => Task.FromException<List<OrderEvent>>(new Exception()),
                x => Task.FromResult(new List<OrderEvent>
                {
                    new() { BetId = 1 },
                    new() { BetId = 2 }
                }));
        
        // Act
        var result = await _target.RetryGetOrderEvents(new byte[] { 0x01, 0x02, 0x03 });
        
        // Assert
        result.Count.Should().Be(2);
        await _orderRepo.OrderEvents.Received(2).GetEventsByTimeStamp(Arg.Any<byte[]>());
    }
    
    [Test]
    public async Task Should_SendSlack_WhenGetOrderEventsRetryFailed()
    {
        // Arrange
        _orderRepo.OrderEvents.GetEventsByTimeStamp(Arg.Any<byte[]>())
            .Returns(
                x => Task.FromException<List<OrderEvent>>(new Exception()),
                x => Task.FromException<List<OrderEvent>>(new Exception()));
        
        // Act
        var result = await _target.RetryGetOrderEvents(new byte[] { 0x01, 0x02, 0x03 });
        
        // Assert
        result.Count.Should().Be(0);
        await _notificationProvider.Received(1)
            .SendNotificationAsync(Arg.Any<string>(), Arg.Any<string>(), Arg.Any<Dictionary<string, string>>());
    }

    [Test]
    public async Task TestRemoveByBatch()
    {
        // Arrange
        var firstBatch = Enumerable.Range(1, 8000).Select(i => new OrderItem { BetId = i }).ToList();
        var secondBatch = Enumerable.Range(8001, 1).Select(i => new OrderItem { BetId = i }).ToList();

        _orderRepo.OrderBatch(Arg.Any<BatchType>())
            .GetEventsByBatchAndDate(Arg.Any<List<int>>())
            .Returns(
                Task.FromResult(firstBatch),
                Task.FromResult(secondBatch), 
                Task.FromResult(new List<OrderItem>()));
        
        // Act
        await _target.RemoveEventsFromBatch(BatchType.Mini, 1);
        
        // Assert
        await _orderRepo.OrderBatchHistory.Received(20).InsertBets(Arg.Is<List<OrderItem>>(l => l.Count == 400));
        await _orderRepo.OrderBatch(Arg.Any<BatchType>()).Received(21).RemoveBets(Arg.Any<List<long>>());
    }
    
    [Test]
    public async Task GetRoundsWithUndeletedBets_B2C_ReturnsCorrectRoundCountMapping()
    {
        // Arrange
        _orderRepo.OrderSummary.GetProcessedOrRejectedBatches(BatchType.Mini).Returns([1, 2, 3]);
        _orderRepo.OrderBatch(BatchType.Mini)
            .GetEventsByBatchAndDate(Arg.Is<List<int>>(list => list.SequenceEqual(new List<int> { 1 })))
            .Returns([new OrderItem { BetId = 1 }, new OrderItem { BetId = 2 }]);
        _orderRepo.OrderBatch(BatchType.Mini)
            .GetEventsByBatchAndDate(Arg.Is<List<int>>(list => list.SequenceEqual(new List<int> { 2 })))
            .Returns([new OrderItem { BetId = 3 }]);
        _orderRepo.OrderBatch(BatchType.Mini)
            .GetEventsByBatchAndDate(Arg.Is<List<int>>(list => list.SequenceEqual(new List<int> { 3 })))
            .Returns([]);

        // Act
        var result = await _target.GetRoundsWithUndeletedBets(BatchType.Mini, UserType.B2C);

        // Assert
        result.Should().HaveCount(2);
        result[1].Should().Be(2);
        result[2].Should().Be(1);
        result.ContainsKey(3).Should().BeFalse();
    }
}
```

### Testing with Complex Argument Matching

```csharp
[Test]
public async Task TestComplexArgumentMatching()
{
    // Exact list matching
    _orderRepo.OrderBatch(BatchType.Mini)
        .GetEventsByBatchAndDate(Arg.Is<List<int>>(list => list.SequenceEqual(new List<int> { 1 })))
        .Returns([new OrderItem { BetId = 123, Round = 1 }]);
    
    // Predicate matching
    await _orderRepo.OrderBatchHistory
        .Received(2)
        .InsertBets(Arg.Is<List<OrderItem>>(l => l.Count == 1 && l.All(b => b.Round == 1)));
    
    // Any matching
    await _notificationProvider.Received(1)
        .SendNotificationAsync(Arg.Any<string>(), Arg.Any<string>(), Arg.Any<Dictionary<string, string>>());
}
```

## Dependency Injection Configuration Examples

### Startup Configuration

```csharp
// DependencyConfig.cs
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;

namespace OrderEngine.StartUp;

public static class DependencyConfig
{
    public static void AddDependencies(this IServiceCollection services, IConfiguration configuration)
    {
        // Services - Most are singleton for stateless operations
        services.AddSingleton<IPaymentService, PaymentService>();
        services.AddSingleton<IOrderPaymentServiceHandler, OrderPaymentServiceHandler>();
        services.AddSingleton<IMessageService, MessageService>();
        services.AddSingleton<IPoolRangeCacheService, PoolRangeCacheService>();
        services.AddSingleton<IMgmtService, MgmtService>();

        // Cache services
        services.AddSingleton<IRedisCache, RedisCache>();
        services.AddSingleton<IRedisLock, RedisLock>();
        services.AddSingleton<ICurrencyRateCache, CurrencyRateCache>();

        // Connection managers with configuration
        services.AddSingleton<IRedisConnectionManager>(s =>
            new RedisConnectionManager(configuration.GetConnectionString("Redis")!));

        // CDC services
        services.AddSingleton<IBatchConfigCdc, BatchConfigCdc>();
        services.AddSingleton<IBatchConfigCdcB2B, BatchConfigCdcB2B>();
        services.AddSingleton<IOrderBatchCdc, OrderBatchCdc>();
        services.AddSingleton<IOrderBatchCdcB2B, OrderBatchCdcB2B>();
        
        // Handlers
        services.AddSingleton<IOrderSummaryHandler, OrderSummaryHandler>();
        services.AddSingleton<IPoolPercentageHandler, PoolPercentageHandler>();
        services.AddSingleton<IRoundHandler, RoundHandler>();
        services.AddSingleton<IChangeLogHandler, ChangeLogHandler>();
        
        // Repositories
        services.AddSingleton<IOrderRepo, OrderRepo>();
        services.AddSingleton<IOrderB2BRepo, OrderB2BRepo>();
    }
}

// Usage in Startup.cs
public class Startup
{
    public void ConfigureServices(IServiceCollection services)
    {
        services.AddDependencies(Configuration);
    }
}
```

## Logging Examples

### Structured Logging Best Practices

```csharp
public class PaymentService(ILogger<PaymentService> logger) : IPaymentService
{
    public async Task ProcessBets(byte[] timestamp, UserType userType)
    {
        // ✅ Good: Structured logging with named parameters
        logger.LogInformation(
            "Processing bets for {UserType} with timestamp: {TimeStamp}", 
            userType, 
            timestamp.ToHexString());
        
        // ✅ Good: Log objects as JSON for debugging
        logger.LogDebug("Raw bets data: {RawBets}", orderEvents.SerializeJson());
        
        // ✅ Good: Log errors with structured data
        logger.LogError(
            "Failed to process {UserType} bets. Error: {Error}, RetryCount: {RetryCount}", 
            userType, error.Message, retryCount);
        
        // ❌ Bad: String interpolation (can't be indexed/searched)
        logger.LogInformation($"Processing bets for {userType}");
        
        // ❌ Bad: Concatenation
        logger.LogInformation("Processing " + userType + " bets");
    }
}
```

## Constants Organization

```csharp
// ApplicationConstant.cs
namespace OrderEngine.Core.Core.Constants;

public static class ApplicationConstant
{
    public const string ApplicationName = "OrderEngine";
    public const int DefaultBatchSize = 400;
    public const int RetryDelayMilliseconds = 100;
}

// KafkaTopicName.cs
public static class KafkaTopicName
{
    public const string OrderSummary = "order.summary";
    public const string OrderB2BSummary = "order.b2b.summary";
    public const string PoolAmount = "order.pool.amount";
}

// RedisKey.cs
public static class RedisKey
{
    public const string CurrentBatch = "order:current:round";
    public const string BatchConfig = "order:pool:config";
    public const string CurrencyRate = "order:currency:rate";
    
    public static string OrderBatchKey(BatchType poolType) => $"order:pool:{poolType}";
}

// Usage
var key = RedisKey.OrderBatchKey(BatchType.Mini);
await kafkaProducer.ProduceAsync(KafkaTopicName.OrderSummary, message);
```

## Error Handling Patterns

### Comprehensive Error Handling with Notifications

```csharp
public class PaymentService(
    ILogger<PaymentService> logger,
    INotificationProvider slackService) : IPaymentService
{
    public async Task<List<OrderEvent>> FetchBetsWithErrorHandling(byte[] lastFetchTime, UserType userType)
    {
        try
        {
            var bets = await GetBetsFromDatabase(lastFetchTime, userType);
            
            if (bets.Count == 0)
            {
                logger.LogWarning("No bets found for {UserType} since {TimeStamp}", 
                    userType, lastFetchTime.ToHexString());
                return [];
            }
            
            return bets;
        }
        catch (DatabaseException ex)
        {
            logger.LogError(ex, "Database error fetching {UserType} bets: {Message}", 
                userType, ex.Message);
            
            await slackService.SendNotificationAsync(
                $"Database Error - {userType} Bets",
                ex.Message,
                new Dictionary<string, string>
                {
                    { "UserType", userType.ToString() },
                    { "Timestamp", lastFetchTime.ToHexString() },
                    { "ErrorType", "DatabaseException" }
                });
            
            throw; // Re-throw if caller needs to handle
        }
        catch (Exception ex)
        {
            logger.LogCritical(ex, "Unexpected error fetching {UserType} bets", userType);
            
            await slackService.SendNotificationAsync(
                $"Critical Error - {userType} Bets",
                $"Unexpected error: {ex.Message}",
                new Dictionary<string, string>
                {
                    { "UserType", userType.ToString() },
                    { "StackTrace", ex.StackTrace ?? "N/A" }
                });
            
            return []; // Return empty list for unexpected errors
        }
    }
}
```

## Batch Processing Patterns

### Advanced Batch Processing with Rate Limiting

```csharp
public class PaymentService(ILogger<PaymentService> logger) : IPaymentService
{
    private const int BatchSize = 400;
    private const int RateLimitDelayMs = 100;

    public async Task ProcessLargeDataSet(BatchType pool, int round)
    {
        var processedCount = 0;
        List<OrderItem> bets;

        do
        {
            // Fetch next batch
            bets = await _repo.OrderBatch(pool).GetEventsByBatchAndDate([round]);
            if (bets.Count == 0) break;

            var numberOfBatches = (int)Math.Ceiling(bets.Count / (double)BatchSize);
            logger.LogInformation(
                "Processing {TotalBets} bets in {BatchCount} batches for Pool {Pool} Round {Round}", 
                bets.Count, numberOfBatches, pool, round);
            
            for (var i = 0; i < numberOfBatches; i++)
            {
                var batch = bets.Skip(i * BatchSize).Take(BatchSize).ToList();
                
                await ProcessSingleBatch(batch, pool, round);
                
                processedCount += batch.Count;
                logger.LogDebug("Processed batch {BatchNumber}/{TotalBatches}, total: {ProcessedCount}", 
                    i + 1, numberOfBatches, processedCount);
                
                // Rate limiting to avoid overwhelming the database
                await Task.Delay(RateLimitDelayMs);
            }
        } while (bets.Count > 0);

        logger.LogInformation(
            "Completed processing {TotalProcessed} bets for Pool {Pool} Round {Round}", 
            processedCount, pool, round);
    }

    private async Task ProcessSingleBatch(List<OrderItem> batch, BatchType pool, int round)
    {
        var betIds = batch.Select(b => b.BetId).ToList();
        
        await _repo.OrderBatchHistory.InsertBets(batch);
        await _repo.OrderBatch(pool).RemoveBets(betIds);
        await _repo.OrderEvents.RemoveBets(betIds);
    }
}
```

## Nullable Reference Types

```csharp
// Enable in .csproj
// <Nullable>enable</Nullable>

namespace OrderEngine.Core.Services.Summary;

public interface IOrderSummaryService
{
    // Nullable return type - method may return null
    Task<OrderSummary?> GetOrderSummary(BatchType type, int round);
    
    // Non-nullable return type - method guarantees a value
    Task<List<OrderStakeSumReport>> GetUnprocessedRoundStakeSumReport();
}

public class OrderSummaryService : IOrderSummaryService
{
    public async Task<OrderSummary?> GetOrderSummary(BatchType type, int round)
    {
        var summary = await _repo.FindByTypeAndRound(type, round);
        return summary; // Can be null
    }
    
    public async Task ProcessSummary(BatchType type, int round)
    {
        var summary = await GetOrderSummary(type, round);
        
        // Null-conditional operator
        var amount = summary?.PoolAmount ?? 0;
        
        // Null check pattern
        if (summary is null)
        {
            logger.LogWarning("Summary not found for {Type} round {Round}", type, round);
            return;
        }
        
        // Pattern matching
        if (summary is { Status: SummaryStatus.Processed, PoolAmount: > 0 })
        {
            await ProcessCompletedSummary(summary);
        }
    }
}
```
