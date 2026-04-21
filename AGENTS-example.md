# AGENTS.md - Example AI Agent Guidelines

This is an example of what a project-specific AGENTS.md looks like after running `/project-context` and customizing the output. Replace this with your own project details.

---

## Project Overview

**ShopOnline** is an ASP.NET Core reference e-commerce application demonstrating clean architecture, domain-driven design, and modern development practices.

### Technology Stack

| Category       | Technology                                                        |
|:--------------|:------------------------------------------------------------------|
| **Backend**   | .NET 8 (C#), ASP.NET Core (Web API + Razor Pages)                 |
| **Frontend**  | Razor Pages, Bootstrap 5                                           |
| **Databases** | SQL Server (via EF Core), Redis (distributed cache)                |
| **Testing**   | xUnit (Unit/Integration), Moq (Mocking), FluentAssertions          |
| **Build/CI**  | dotnet CLI, GitHub Actions                                         |

### Project Structure

```
/
├── src/
│   ├── Web/                      # ASP.NET Core web application
│   │   ├── Controllers/          # MVC controllers
│   │   ├── Pages/                # Razor pages
│   │   └── appsettings.json
│   ├── ApplicationCore/          # Business logic and domain models
│   │   ├── Services/             # Application services
│   │   ├── Entities/             # Domain entities
│   │   ├── Interfaces/           # Abstractions
│   │   └── Specifications/       # Query specifications
│   └── Infrastructure/           # Data access and external concerns
│       ├── Data/                 # EF Core DbContext and migrations
│       └── Services/             # Infrastructure service implementations
├── tests/
│   ├── UnitTests/                # Unit tests (xUnit + Moq)
│   └── IntegrationTests/         # Integration tests (WebApplicationFactory)
└── docs/
    └── plans/                    # Implementation plan files
```

---

## Build and Test Commands

```bash
# Restore and build
dotnet restore
dotnet build --no-restore

# Run the web app
cd src/Web
dotnet run

# Run all tests
dotnet test

# Run unit tests only
dotnet test tests/UnitTests/UnitTests.csproj

# Run integration tests only
dotnet test tests/IntegrationTests/IntegrationTests.csproj

# Run tests with coverage
dotnet test --collect:"XPlat Code Coverage"
```

---

## Code Style Guidelines

### Architecture Patterns

- **Layered architecture**: Controller → Service → Repository
- **Specification pattern** for complex queries
- Constructor injection for all dependencies
- Async/await throughout

### Naming Conventions

- PascalCase for public members, _camelCase for private fields
- File-scoped namespaces, nullable reference types enabled
- 4-space indentation

### Code Quality

```csharp
// ✅ Prefer — use collection count over LINQ
if (items.Count == 0)

// ❌ Avoid
if (!items.Any())
```

```csharp
// ✅ Prefer — mark methods static when they don't access instance data
private static decimal CalculateDiscount(decimal price, int quantity)

// ❌ Avoid — unnecessary instance method
private decimal CalculateDiscount(decimal price, int quantity)
```

---

## Testing Instructions

| Test Type | Project | Purpose |
|-----------|---------|---------|
| **Unit Tests** | `UnitTests` | Business logic in isolation |
| **Integration Tests** | `IntegrationTests` | Full request pipeline with test database |

### Unit Test Pattern

```csharp
public class BasketServiceTests
{
    private readonly Mock<IBasketRepository> _mockRepo;
    private readonly BasketService _sut;

    public BasketServiceTests()
    {
        _mockRepo = new Mock<IBasketRepository>();
        _sut = new BasketService(_mockRepo.Object);
    }

    [Fact]
    public async Task AddItemToBasket_WithValidItem_ShouldAddSuccessfully()
    {
        // Arrange
        var basket = new Basket("buyer-123");
        _mockRepo.Setup(r => r.GetByIdAsync(It.IsAny<int>()))
            .ReturnsAsync(basket);

        // Act
        await _sut.AddItemToBasket(basket.Id, catalogItemId: 1, price: 9.99m, quantity: 1);

        // Assert
        basket.Items.Should().HaveCount(1);
        _mockRepo.Verify(r => r.UpdateAsync(basket), Times.Once);
    }
}
```

### Rules

1. Always run tests after writing them — a passing test executes successfully, not just compiles
2. Build must succeed with 0 errors before considering a task complete
3. Follow existing test patterns before creating new ones

---

## Security Considerations

- Never commit secrets to Git
- Use environment variables or user secrets for local development
- All API endpoints require authentication in non-development environments
- Database schema changes require manual coordination — stop and ask first

---

## Development Workflow

1. Check for an existing plan in `docs/plans/` before implementing a feature
2. Always build after backend code changes: `dotnet build --no-restore`
3. Run relevant tests before committing
4. Ask: "Do you want to review the code using the code review command?"

---

**End of AGENTS.md**
