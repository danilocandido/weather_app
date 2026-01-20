# Weather App

A Rails application for weather forecast lookup by postal code, featuring intelligent caching and performance optimization.

## Dependencies

If you prefer to run without Docker, you'll need:

- Ruby 4.0.1
- Rails 8.1.0
- Redis (for caching)

## Running the Application

### With Docker (Recommended)

The simplest and most consistent way to run the application is through Docker Compose. The setup automatically builds the Alpine-based Rails image and starts the Redis service needed for caching.

```bash
docker-compose build && docker-compose up
```

This command will:

1. Build the Docker image for the Rails application
2. Start the application container (accessible at `http://localhost:3000`)
3. Start the Redis container (used internally for caching)

The first execution may take a few minutes while dependencies are downloaded and compiled.

### Without Docker (Local)

If you prefer to run locally without containers:

```bash
bundle install
redis-server
rails server
```

The application will be available at `http://localhost:3000`.

## Running Tests

To validate that everything is working correctly, execute the test suite:

```bash
bundle exec rspec spec
```

The tests include integration tests for the weather forecast flow and unit tests for the OpenWeatherMap service with recorded cassettes (using VCR).
