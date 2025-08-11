## Cash Register

A simple terminal (CLI) application for a cash register with flexible discount rules. You can scan products into a cart and compute the total. The codebase is small, readable, maintainable, and covered by automated tests (TDD).

### Requirements
- Ruby 3.x (tested locally with Ruby 3.2.2 on macOS arm64)
- Bundler (lockfile generated with 2.7.1)

### Quickstart
```bash
# Setup
bundle install

# Run tests
bundle exec rspec

# Run linter
bundle exec rubocop

# Run the CLI
ruby cash_register.rb
```

### Products and discount rules
| Code | Product | Price | Discount Rule |
|------|---------|-------|--------------|
| GR1 | Green Tea | 3.11€ | Buy One Get One Free |
| SR1 | Strawberries | 5.00€ | Bulk: 3+ items = 4.50€ each |
| CF1 | Coffee | 11.23€ | Volume: 3+ items = 2/3 price |

### Test scenarios from the challenge
| Basket | Expected Total |
|--------|----------------|
| `GR1,GR1` | `3.11€` |
| `SR1,SR1,GR1,SR1` | `16.61€` |
| `GR1,CF1,SR1,CF1,CF1` | `30.57€` |

All scenarios are covered by automated tests in `spec/src/checkout_spec.rb`.

### Usage
Run the application:
```bash
ruby cash_register.rb
```

Available commands:
- `GR1`, `SR1`, `CF1`: adds the product to the cart
- `total`: prints the current total
- `clear`: clears the cart
- `exit`: quits the application

Example:
```
Enter product code: gr1
Added: Green Tea
Enter product code: total
Total: 3.11€
Enter product code: exit
```

### Architecture and SOLID principles
The design emphasizes clear responsibilities and loose coupling:

- `Product`: Holds only product data (`code`, `name`, `price`).
- `Cart`: Manages the list of items and basic actions (`add`, `clear`).
- `DiscountRule::*`: Each class represents a single discount rule (`BuyOneGetOneFree`, `Bulk`, `Percentage`). You can add new discount rules by creating new classes without changing existing ones.
- `Checkout`: Calculates the total using the cart and the provided discount rules. It only expects two things from a discount rule: a `product_code` and an `apply(items)` method.
- `CashRegister`: CLI layer that wires everything together and provides the interactive experience.

### How this relates to SOLID
- Single Responsibility: Each class focuses on one job (data, cart behavior, discount rules, total calculation, CLI orchestration).
- Open/Closed: You add new discount rules by creating new classes; existing code does not need to change.
- Liskov Substitution: Any discount rule that follows the simple contract can replace another without surprises.
- Interface Segregation: The discount rule contract is minimal and focused: `product_code` and `apply(items)`.
- Dependency Inversion: High-level code (`Checkout`, CLI) depends on the small discount rule contract, not on specific rule implementations.

### Project structure
```
cash/
  cash_register.rb         # CLI entry point
  src/
    product.rb             # Product entity
    cart.rb                # Cart operations
    discount_rule.rb       # Discount rules
    checkout.rb            # Total computation
  spec/                    # Test suite (RSpec + SimpleCov)
  Gemfile / Gemfile.lock   # Dependencies
```
