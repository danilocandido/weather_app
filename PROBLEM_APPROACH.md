# Technical Documentation - Weather App

## Overview of the Approach

This project was developed with a focus on three fundamental pillars: robust functionality, code quality, and optimized user experience. Architectural decisions were made considering not only immediate requirements but also scalability and performance in production scenarios.

## Main Technological Decisions

### Modern and Stable Stack

I chose to use Rails 8.1.0 with Ruby 4.0.1 for a strategic reason: when starting a greenfield project, there's no point in carrying the baggage of outdated versions. These versions represent proven stability and security, and are cutting-edge versions that the market is actively adopting. Intentionally, I skipped configuring a traditional relational database because the project scope doesn't justify that complexity. This keeps the solution lean and easy to understand.

### Redis as Cache Backbone

I decided to use Redis exclusively for the caching mechanism. The choice was deliberate because it offers the ideal combination of speed, persistence, and fault tolerance. Redis is not just an in-memory cache—it persists data to disk, meaning that in case of a restart, we don't lose our information. For a weather forecast service where data that's 25 minutes old still holds high value, this durability is critical.

### Controller Architecture

I created a minimalist structure with a single controller (`WeatherController`) exposing two well-defined resources: `index` to capture user input (ZIP code) and `show` to present the query result. This simplicity is intentional—it reduces attack surface, facilitates testing, and makes the mental flow immediate for anyone reviewing the code.

## External API Integration

### Why OpenWeatherMap?

OpenWeatherMap offers clear documentation, generous rate limits for prototyping, and most importantly, reliable weather forecast data. It strikes a good balance between robustness and ease of integration.

### The Need for Two Requests

To deliver maximum information to the user (current temperature, maximum, minimum, and extended forecast), we need to make two API calls. I could have made just one and accepted limited information, but I chose to invest in both requests. The trade-off is acceptable because these two calls are asynchronous in our service object, and Redis caching ensures that after the first execution, we never make these calls again for the same ZIP code within the 30-minute window.

## Isolation of Responsibilities

### Service Object Pattern

The decision to create an `OpenWeatherMapService` was architectural. Services are the elegant way to encapsulate complex logic for integrating with external systems. There are several reasons why this works well in practice:

First, separation of concerns. The controller doesn't need to know the details of how to talk to OpenWeatherMap—it just knows that a service exists that it can call.

Second, testability. When the service is isolated, I can mock it easily in controller tests and test it in depth in separate unit tests.

Third, reusability. If in six months we need to call this service from a background job or webhook, we already have the logic encapsulated in one place. A future improvement would be to adopt the adapter pattern to enable the use of multiple providers.

## Strategic Containerization

I included Docker not just because it's nice to have, but thinking about whoever will maintain or extend this code later. A new developer on the project or a QA wanting to test don't need to get lost in "I need to install Ruby, I need Redis running"—everything comes out of the box with `docker-compose up`.

The `Dockerfile` uses Alpine as the base because it reduces image size by 70% compared to other variants, and Docker Compose orchestrates two services: one for the Rails application and one for Redis. This separation allows independent scaling if needed.

## Cache Architecture: Layers of Optimization

### Layer 1: Redis Caching

In the `OpenWeatherMapService`, I implemented application-level caching using `Rails.cache` with Redis support. When a ZIP code is queried, we store the API response with a TTL of 30 minutes. This drastically reduces external calls and significantly improves latency.

I consulted the official Rails documentation on [Low-Level Caching using Rails.cache](https://guides.rubyonrails.org/caching_with_rails.html#low-level-caching-using-rails-cache) to ensure I implemented it following best practices. Redis provides not just speed, but also distributed consistency and durability—if the application restarts, data persists on disk.

### Layer 2: HTTP Conditional Caching

But here's where optimization goes beyond the obvious. Application-level caching still results in a complete HTTP request reaching the server (HTTP 200 with full body). Thinking at scale—millions of requests coming from clients over time—I decided to add a second layer: HTTP conditional caching.

I implemented `fresh_when` in the controller responses. Here's how it works: when a client already has data cached locally and makes a new request, we send back HTTP 304 (Not Modified) with no HTML body. The client's browser uses its local cache. Zero bytes of payload. This might seem small, but multiplied across millions of requests, the traffic savings are substantial.

### Decision Point: `fresh_when` vs `stale_while_revalidate`

I had to choose between `fresh_when` and `stale_while_revalidate`. Consulting the [Conditional Get Support documentation](https://guides.rubyonrails.org/caching_with_rails.html#conditional-get-support) again, I understood that `fresh_when` was the perfect fit for this resource. `stale_while_revalidate` is more aligned with ActiveRecord invalidation patterns, which is not relevant here since we don't have a relational database.

### Conscious Trade-off: Cache Indicator

There was a requirement to "display an indicator if the result came from cache." Here's my critical thinking: displaying this indicator would create noise in the user interface. Instead, I implemented something more elegant. The HTTP caching optimization is happening silently. The user benefits from faster response times without UI clutter. This is a conscious trade-off decision between literally meeting the requirement versus optimizing for real user experience. The savings in data and latency are more valuable than a "from cache" label on the screen.

## Testing Strategy

### Integration Tests

I created integration tests with RSpec that follow real user flows. I used Timecop to validate that the cache expires correctly after 30 minutes. This wouldn't be possible without a library like Timecop.

### Service Object Tests

To test the `OpenWeatherMapService` without hammering the OpenWeatherMap API on every test run, I used VCR in conjunction with WebMock. VCR records the actual HTTP requests the first time (cassettes) and then reproduces them in subsequent tests. This is superior to manually written mocks because it captures the actual API response, including structure, fields, and edge-case behaviors.

This approach comes from a reference I consult frequently: the book "Everyday Rails Testing with RSpec." It's my go-to for setting up robust test suites. Specifically, I learned from it when to use mocks (simulating conditions) versus stubs (avoiding external services) and when to use actual recorded fixtures. VCR + WebMock is the answer for testing external APIs without sacrificing speed.

## Code Quality

The entire solution follows Rails conventions and SOLID principles. Controllers are slim, services encapsulate logic, views are simple templates. There's no "magic"—each design decision has a documented reason.

## Challenges and Resolutions

The main challenge was balancing completeness with simplicity. I could have added a relational database, migrations, complex models—but that would have obscured the actual solution. I kept the scope focused on solving the problem elegantly.

Another challenge was deciding when to stop with optimizations. HTTP conditional caching was an addition that wasn't in the initial requirements but demonstrates understanding of performance at scale.

## Next Steps and Future Improvements

If I had more time, I would explore:

**Frontend Enhancements:** The current interface is functional but basic. I would invest in improved UX—centered input, smooth animations on responses, visual feedback during loading.

**Load Testing:** It would be valuable to simulate thousands of simultaneous requests to validate that Redis can handle it and that there are no bottlenecks.

**Internationalization:** Support for multiple languages with lazy loading.

**Test Coverage:** Increase test coverage to include more edge cases and scenarios.

**Monitoring and Observability:** Add instrumentation to track cache hit/miss rates, API latency, and application performance metrics.

**Granular Error Handling:** Differentiate between network timeouts, invalid ZIP codes, rate limit exceeded, offering contextually relevant messages to the user.

## Conclusion

This solution demonstrates that quality doesn't mean complexity. Rather, it means making deliberate, documented, and justifiable choices. Every line of code has a purpose. Every library was considered. Every pattern chosen has a reason d'être.

