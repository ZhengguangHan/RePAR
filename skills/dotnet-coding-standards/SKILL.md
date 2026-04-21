---
name: dotnet-coding-standards
description: .NET coding standards and best practices for ASP.NET Core applications. Covers naming conventions, project structure, async patterns, dependency injection, testing patterns, error handling, and performance optimization. Use when writing or reviewing .NET C# code, implementing new features, refactoring, or setting up project structure.
---

# .NET Coding Standards & Best Practices

## Code Quality Principles

### 1. Readability First

Code is read more than written. Prioritize clarity over cleverness.

```csharp
// ✅ Good: Clear, self-documenting code
public async Task<List<OrderItem>> GetEventsByBatchAndDate(int round, DateTime date)
{
    var bets = await _repository.OrderBatch(BatchType.Mini)
        .GetEventsByBatchAndDate([round]);
    
    if (bets.Count == 0) return [];
    
    return bets.Where(b => b.SettledDate == date).ToList();
}

// ❌ Bad: Unclear, requires mental parsing
public async Task<List<OrderItem>> GBR(int r, DateTime d)
{
    var b = await _repository.OrderBatch(BatchType.Mini).GetEventsByBatchAndDate([r]);
    return b.Count == 0 ? [] : b.Where(x => x.SettledDate == d).ToList();
}
```

**Key Points:**
- Use clear, descriptive variable names (`bets` not `b`, `round` not `r`)
- Self-documenting code preferred over comments
- Consistent formatting and spacing
- Break complex expressions into readable steps

### 2. KISS (Keep It Simple, Stupid)

Choose the simplest solution that works. Avoid over-engineering.

```csharp
// ✅ Good: Simple, straightforward
public IOrderBatchRepository OrderBatch(BatchType type)
{
    if (_orderBatchRepositories.TryGetValue(type, out var pool))
    {
        return pool;
    }
    
    _orderBatchRepositories[type] = new OrderBatchRepository(_service.GetClient(DbRole.OrderDB).GetDatabase("OrderDB"), type);
    return _orderBatchRepositories[type];
}

// ❌ Bad: Over-engineered with unnecessary patterns
public IOrderBatchRepository OrderBatch(BatchType type)
{
    var strategy = _repositoryFactoryStrategyProvider
        .GetStrategy(type)
        .CreateFactory()
        .BuildRepository(new RepositoryConfiguration
        {
            Type = type,
            ConnectionString = _connectionStringProvider.GetConnectionString(DbRole.OrderDB),
            CachePolicy = CachePolicy.Default
        });
    
    return _cacheManager.GetOrAdd(type.ToString(), () => strategy);
}
```

**Key Points:**
- Simplest solution that works
- Avoid premature abstraction
- No speculative features
- Easy to understand > clever code

### 3. DRY (Don't Repeat Yourself)

Extract common logic to avoid duplication.

```csharp
// ✅ Good: Reusable method
public async Task MoveOrderBatchToHistory()
{
    var pools = [BatchType.Mini, BatchType.Minor, BatchType.Major, BatchType.Mega];
    foreach (var pool in pools)
    {
        var rounds = await _orderRepo.OrderSummary.GetProcessedOrRejectedBatches(pool);
        foreach (var round in rounds)
        {
            await RemoveEventsFromBatch(pool, round);
        }
    }
}

// Common logic extracted into reusable method
public async Task RemoveEventsFromBatch(BatchType pool, int round)
{
    const int batchSize = 400;
    // Batch processing logic (used by both B2C and B2B)
}

// ❌ Bad: Duplicated code
public async Task MoveOrderBatchToHistory()
{
    // Mini pool logic
    var miniBatches = await _orderRepo.OrderSummary.GetProcessedOrRejectedBatches(BatchType.Mini);
    foreach (var round in miniBatches)
    {
        const int batchSize = 400;
        var bets = await _orderRepo.OrderBatch(BatchType.Mini).GetEventsByBatchAndDate([round]);
        // ... 20 lines of batch processing
    }
    
    // Minor pool logic (exact same code repeated)
    var minorBatches = await _orderRepo.OrderSummary.GetProcessedOrRejectedBatches(BatchType.Minor);
    foreach (var round in minorBatches)
    {
        const int batchSize = 400;
        var bets = await _orderRepo.OrderBatch(BatchType.Minor).GetEventsByBatchAndDate([round]);
        // ... 20 lines of batch processing (duplicated)
    }
    // ... repeated for Major and Mega
}
```

**Key Points:**
- Extract common logic into methods
- Use handlers for strategy patterns (B2C vs B2B)
- Create reusable repositories and services
- Share constants and utilities

### 4. YAGNI (You Aren't Gonna Need It)

Don't build features before they're needed. Add complexity only when required.

```csharp
// ✅ Good: Simple, meets current requirements
public class PaymentService(IOrderRepo orderRepo, ILogger<PaymentService> logger) : IPaymentService
{
    public async Task<List<OrderEvent>> GetOrderEvents(byte[] lastFetchTime)
    {
        return await orderRepo.OrderEvents.GetEventsByTimeStamp(lastFetchTime);
    }
}

// ❌ Bad: Over-designed for potential future needs
public class PaymentService(
    IOrderRepo orderRepo,
    ILogger<PaymentService> logger,
    ICacheManager cacheManager,
    ICircuitBreakerPolicy circuitBreaker,
    IMetricsCollector metrics,
    IFeatureToggleService featureToggles) : IPaymentService
{
    public async Task<List<OrderEvent>> GetOrderEvents(
        byte[] lastFetchTime,
        BetFetchOptions? options = null,
        CancellationToken cancellationToken = default)
    {
        // Complex caching logic we don't need yet
        var cacheKey = $"bets:{lastFetchTime.ToHexString()}";
        if (options?.UseCache ?? false && await cacheManager.ExistsAsync(cacheKey))
        {
            return await cacheManager.GetAsync<List<OrderEvent>>(cacheKey);
        }
        
        // Circuit breaker we don't need yet
        return await circuitBreaker.ExecuteAsync(async () =>
        {
            metrics.Increment("bets.fetch.attempts");
            var result = await orderRepo.OrderEvents.GetEventsByTimeStamp(lastFetchTime);
            
            if (options?.UseCache ?? false)
            {
                await cacheManager.SetAsync(cacheKey, result, TimeSpan.FromMinutes(5));
            }
            
            return result;
        });
    }
}
```

**Refactoring Strategy:**
```csharp
// Start simple
public async Task<List<OrderEvent>> GetOrderEvents(byte[] lastFetchTime)
{
    return await orderRepo.OrderEvents.GetEventsByTimeStamp(lastFetchTime);
}

// Add retry when failures occur
protected internal async Task<List<OrderEvent>> RetryGetOrderEvents(byte[] lastFetchTime)
{
    var policy = Policy.Handle<Exception>()
        .WaitAndRetryAsync(2, _ => TimeSpan.FromMilliseconds(100));
    
    return await policy.ExecuteAsync(() => GetOrderEvents(lastFetchTime));
}

// Add caching only when performance becomes an issue
// Add circuit breakers only when cascading failures occur
// Refactor as needs arise, not before
```

**Key Points:**
- Start with minimal implementation
- Add features when requirements are clear
- Refactor when patterns emerge
- Don't speculate on future needs

### Applying Quality Principles Together

```csharp
// ✅ Excellent: Readable, simple, DRY, and only what's needed
public class OrderPaymentServiceHandler(
    IOrderPaymentService orderPaymentService,
    IOrderB2BPaymentService orderB2BPaymentService) : IOrderPaymentServiceHandler
{
    public IOrderPaymentService GetOrderPaymentService(UserType userType)
    {
        return userType == UserType.B2B ? orderB2BPaymentService : orderPaymentService;
    }
}

// Usage - clear and simple
await orderPaymentServiceHandler.GetOrderPaymentService(userType).Process(orderEvents);
```

This handler is:
- **Readable**: Clear intent, obvious what it does
- **Simple**: No unnecessary complexity
- **DRY**: Eliminates B2C/B2B conditional duplication throughout the codebase
- **YAGNI**: Only handles current need (switching between two implementations)

## Project Structure

### Solution Organization

```
Solution.sln
├── ProjectName/                    # Main application (API/Web)
│   ├── Controllers/
│   ├── StartUp/                    # Configuration classes
│   ├── Consumers/                  # Message consumers (Kafka, etc.)
│   └── Views/                      # MVC views if applicable
├── ProjectName.Core/               # Business logic layer
│   ├── Core/
│   │   ├── Constants/
│   │   └── Context/
│   ├── Jobs/Hangfire/             # Background jobs
│   ├── Models/                     # Domain models
│   ├── MongoDBCDC/                # Change data capture
│   ├── Redis/
│   ├── Repositories/              # Data access
│   └── Services/                  # Business services
│       └── [Feature]/
│           ├── Handler/           # Strategy pattern handlers
│           ├── I[Feature]Service.cs
│           └── [Feature]Service.cs
├── ProjectName.UnitTests/         # Unit tests (xUnit/NUnit)
└── SDK.ProjectName.*/             # Shared SDKs/models
```

### Key Principles

- **Separation of concerns**: Main app (controllers), Core (logic), Tests
- **Feature folders**: Group related services, handlers, and interfaces together
- **Explicit interfaces**: Every service should have an interface (`IServiceName`)
- **Handler pattern**: Use handlers for strategy/factory patterns

## Naming Conventions

### Files and Namespaces

```csharp
// ✅ File: PaymentService.cs
namespace OrderEngine.Core.Services.Bets;

public class PaymentService : IPaymentService
{
    // File-scoped namespace (C# 10+)
}

// ✅ Interface file: IPaymentService.cs
namespace OrderEngine.Core.Services.Bets;

public interface IPaymentService
{
    Task<byte[]> ProcessRawBetsUpsertIntoPools(byte[] lastFetchTime, UserType userType = UserType.B2C);
}
```

### Naming Rules

| Type | Convention | Example |
|------|-----------|---------|
| Classes | PascalCase | `PaymentService`, `OrderRepo` |
| Interfaces | I + PascalCase | `IPaymentService`, `IOrderRepo` |
| Methods | PascalCase | `ProcessRawBets()`, `GetSummary()` |
| Private fields | _camelCase | `_logger`, `_orderRepo` |
| Parameters | camelCase | `lastFetchTime`, `userType` |
| Constants | PascalCase | `BatchType.Mini` |
| Local variables | camelCase | `orderEvents`, `result` |

### Repository Naming

```csharp
// Pattern: [Entity]Repository for implementation
public class OrderBatchRepository : IOrderBatchRepository { }

// Pattern: I[Entity]Repository for interface
public interface IOrderBatchRepository { }

// Pattern: [Aggregate]Repo for aggregates
public class OrderRepo : IOrderRepo
{
    public IOrderBatchRepository OrderBatch(BatchType type) { }
    public IOrderEventsRepository OrderEvents { get; }
}
```

## Dependency Injection

### Service Registration

```csharp
// ✅ Centralized in StartUp/DependencyConfig.cs
public static class DependencyConfig
{
    public static void AddDependencies(this IServiceCollection services, IConfiguration configuration)
    {
        // Services - use appropriate lifetime
        services.AddSingleton<IPaymentService, PaymentService>();
        services.AddSingleton<IRedisCache, RedisCache>();
        
        // Handlers
        services.AddSingleton<IOrderSummaryHandler, OrderSummaryHandler>();
        
        // Repositories
        services.AddSingleton<IOrderRepo, OrderRepo>();
    }
}
```

### Constructor Injection

```csharp
// ✅ Primary constructor syntax (C# 12+)
public class PaymentService(
    IOrderRepo orderRepo,
    ILogger<PaymentService> logger,
    INotificationProvider slackService,
    IOrderB2BRepo orderB2BRepo,
    IOrderPaymentServiceHandler orderPaymentServiceHandler) : IPaymentService
{
    // Dependencies are automatically assigned as private readonly fields
}

// ❌ Avoid: Manual field assignment
public class PaymentService : IPaymentService
{
    private readonly IOrderRepo _orderRepo;
    
    public PaymentService(IOrderRepo orderRepo)
    {
        _orderRepo = orderRepo;
    }
}
```

### Service Lifetimes

- **Singleton**: Stateless services, caches, repositories (most common)
- **Scoped**: Request-scoped services, DbContext
- **Transient**: Lightweight, stateless utilities

## Async/Await Patterns

### Always Use Async All the Way

```csharp
// ✅ Async method signature
public async Task<byte[]> ProcessRawBetsUpsertIntoPools(byte[] lastFetchTime, UserType userType = UserType.B2C)
{
    var orderEvents = await RetryGetOrderEvents(lastFetchTime, userType);
    if (orderEvents.Count <= 0) return lastFetchTime;
    
    await orderPaymentServiceHandler.GetOrderPaymentService(userType).Process(orderEvents);
    return orderEvents.Last().Tstamp;
}

// ✅ Interface definition
public interface IPaymentService
{
    Task<byte[]> ProcessRawBetsUpsertIntoPools(byte[] lastFetchTime, UserType userType = UserType.B2C);
    Task MoveOrderBatchToHistory();
}
```

### Avoid Sync Over Async

```csharp
// ❌ Never block async with .Result or .Wait()
var result = GetDataAsync().Result; // Deadlock risk!

// ✅ Use async/await
var result = await GetDataAsync();
```

## Error Handling

### Retry Policies with Polly

```csharp
// ✅ Use Polly for transient errors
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
```

### Structured Logging

```csharp
// ✅ Use structured logging with named parameters
logger.LogInformation("GetOrderEvents {UserType} timestamp: {TimeStamp}, bets: {RawBets}", 
    userType, lastFetchTime.ToHexString(), orderEvents.SerializeJson());

// ❌ Avoid string interpolation in logs
logger.LogInformation($"Processing {count} items"); // Can't be indexed
```

## Testing Patterns

### Unit Test Structure (xUnit)

```csharp
public class PaymentServiceTest
{
    private readonly IOrderRepo _orderRepo;
    private readonly ILogger<PaymentService> _logger;
    private readonly PaymentService _target;
    
    public PaymentServiceTest()
    {
        // Arrange - Use NSubstitute for mocking
        _orderRepo = Substitute.For<IOrderRepo>();
        _logger = Substitute.For<ILogger<PaymentService>>();
        _target = new PaymentService(_orderRepo, _logger, ...);
    }
    
    [Fact]
    public async Task MoveOrderBatchToHistory_Success()
    {
        // Arrange
        _orderRepo.OrderSummary.GetProcessedOrRejectedBatches(Arg.Any<BatchType>())
            .Returns([1, 2]);
        
        // Act
        await _target.MoveOrderBatchToHistory();
        
        // Assert - Use FluentAssertions
        await _orderRepo.OrderBatchHistory
            .Received(2)
            .InsertBets(Arg.Is<List<OrderItem>>(l => l.Count == 1));
    }
}
```

### Test Naming Convention

```csharp
// Pattern: [MethodName]_[Scenario]_[ExpectedResult]
[Fact]
public async Task GetRoundsWithUndeletedBets_B2C_ReturnsCorrectRoundCountMapping() { }

[Fact]
public async Task Should_Retry_WhenGetOrderEventsError() { }

[Fact]
public async Task Should_SendSlack_WhenGetOrderEventsRetryFailed() { }
```

### Testing Best Practices

- Use xUnit test classes (no attribute needed, discovered by convention)
- Use constructor injection for test setup (not `[SetUp]` methods)
- Use `NSubstitute` for mocking: `Substitute.For<IInterface>()`
- Use `FluentAssertions` for assertions: `.Should().Be()`, `.Should().Contain()`
- Use `Arg.Any<T>()`, `Arg.Is<T>(predicate)` for argument matching
- Test both positive and negative cases
- Use `[Fact]` for single test cases
- Use `[Theory]` with `[InlineData]` for parameterized tests

## Handler Pattern

### When to Use Handlers

Use handlers for:
- Strategy pattern implementation
- Switching between multiple implementations (B2C vs B2B)
- Complex conditional logic

```csharp
// Handler interface
public interface IOrderPaymentServiceHandler
{
    IOrderPaymentService GetOrderPaymentService(UserType userType);
}

// Handler implementation
public class OrderPaymentServiceHandler(
    IOrderPaymentService orderPaymentService,
    IOrderB2BPaymentService orderB2BPaymentService) : IOrderPaymentServiceHandler
{
    public IOrderPaymentService GetOrderPaymentService(UserType userType)
    {
        return userType == UserType.B2B ? orderB2BPaymentService : orderPaymentService;
    }
}

// Usage in service
await orderPaymentServiceHandler.GetOrderPaymentService(userType).Process(orderEvents);
```

## Performance & Best Practices

### Batch Processing

```csharp
// ✅ Process in batches to avoid memory issues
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
            await ProcessBatch(batch);
            await Task.Delay(100); // Rate limiting
        }
    } while (bets.Count > 0);
}
```

### LINQ Best Practices

```csharp
// ✅ Use LINQ for readability
var removedBetIds = batch.Select(poolBet => poolBet.BetId).ToList();
var firstBatch = Enumerable.Range(1, 8000).Select(i => new OrderItem { BetId = i }).ToList();

// ✅ Use collection expressions (C# 12+)
var pools = new List<BatchType> { BatchType.Mini, BatchType.Minor, BatchType.Major, BatchType.Mega };

// Or shorter collection expression syntax
var pools = [BatchType.Mini, BatchType.Minor, BatchType.Major, BatchType.Mega];
```

### Repository Pattern

```csharp
// ✅ Aggregate repositories with factory methods
public class OrderRepo : IOrderRepo
{
    private readonly Dictionary<BatchType, IOrderBatchRepository> _orderBatchRepositories;
    
    public IOrderBatchRepository OrderBatch(BatchType type)
    {
        if (_orderBatchRepositories.TryGetValue(type, out var pool))
        {
            return pool;
        }
        
        _orderBatchRepositories[type] = new OrderBatchRepository(_service.GetClient(DbRole.OrderDB).GetDatabase("OrderDB"), type);
        return _orderBatchRepositories[type];
    }
    
    // Direct property access for non-pooled repositories
    public IOrderEventsRepository OrderEvents { get; }
}
```

## Code Organization

### Internal Test Visibility

```csharp
// ✅ Use InternalsVisibleTo for testing internal methods
[assembly: InternalsVisibleTo("OrderEngine.UnitTests")]

namespace OrderEngine.Core.Services.Bets;

public class PaymentService : IPaymentService
{
    // Can be tested from unit tests
    protected internal async Task<List<OrderEvent>> RetryGetOrderEvents(...) { }
}
```

### Constants Organization

```csharp
// ✅ Group constants by category in separate classes
public static class KafkaTopicName
{
    public const string OrderSummary = "order.summary";
    public const string PoolAmount = "order.pool.amount";
}

public static class RedisKey
{
    public const string CurrentBatch = "order:current:round";
    public const string BatchConfig = "order:pool:config";
}
```

## Common Patterns

### Nullable Reference Types

```csharp
// ✅ Enable nullable reference types (project-wide in .csproj)
// Use ? for nullable return types
public async Task<OrderSummary?> GetOrderSummary(BatchType type, int round)
{
    var summary = await _repo.FindByTypeAndRound(type, round);
    return summary; // Can be null
}
```

### Conditional Early Returns

```csharp
// ✅ Early return for guard clauses
public async Task<byte[]> ProcessRawBetsUpsertIntoPools(byte[] lastFetchTime, UserType userType = UserType.B2C)
{
    var orderEvents = await RetryGetOrderEvents(lastFetchTime, userType);
    if (orderEvents.Count <= 0) return lastFetchTime; // Early return
    
    await orderPaymentServiceHandler.GetOrderPaymentService(userType).Process(orderEvents);
    return orderEvents.Last().Tstamp;
}
```

### Method Length

- Keep methods focused and single-purpose
- Extract complex logic into separate methods
- Aim for < 30 lines per method (guideline, not rule)

## Quick Reference Checklist

When writing .NET code, verify:

### Code Quality
- [ ] Code is readable with clear variable/method names
- [ ] Simplest solution that solves the problem (KISS)
- [ ] No duplicated code, common logic extracted (DRY)
- [ ] No speculative features or premature optimization (YAGNI)
- [ ] Methods are focused and single-purpose (< 30 lines guideline)

### .NET Patterns
- [ ] All async methods return `Task` or `Task<T>`
- [ ] Dependencies injected via constructor (primary constructor syntax)
- [ ] Services registered in `DependencyConfig.cs`
- [ ] Interfaces defined for all services
- [ ] File-scoped namespaces used
- [ ] Private fields prefixed with `_`
- [ ] Nullable reference types properly annotated

### Error Handling & Logging
- [ ] Structured logging with named parameters
- [ ] Retry policies for transient errors
- [ ] Notifications sent for critical errors

### Testing
- [ ] Unit tests follow `[MethodName]_[Scenario]_[ExpectedResult]` naming
- [ ] Tests use NSubstitute for mocking
- [ ] Assertions use FluentAssertions
- [ ] xUnit `[Fact]` and `[Theory]` attributes used correctly

### Performance
- [ ] Batch processing for large data operations
- [ ] Rate limiting where appropriate
- [ ] Early returns for guard clauses

## Additional Resources

For detailed examples of specific patterns, see [examples.md](examples.md).
