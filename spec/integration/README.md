# Integration Tests

This directory contains integration tests that verify omniauth-identity works correctly within actual web application frameworks.

## Structure

- `spec/integration/*_spec.rb` - Integration test specs
- `spec/dummies/` - Minimal dummy Sinatra, Roda, and Hanami applications for testing
- `spec/internal/` - Minimal dummy Rails application for testing

## Frameworks Tested

1. **Sinatra + Sequel** - Minimal framework with lightweight ORM
2. **Roda + ROM** - Modern minimal stack with Ruby Object Mapper
3. **Hanami + ROM** - Full-featured modern framework with Ruby Object Mapper
4. **Rails + ActiveRecord** (via Combustion) - Want to build a blog in 15 minutes?

The same shared examples (`spec/integration/support/shared_examples.rb`) run against each of them. They register
and log in with Capybara, through the forms that the strategy serves and with its default options.
OmniAuth's test mode stays off, since it would bypass the strategy.

## Running Tests

The gems for these tests are only in the `integration` appraisals, which run on the current Ruby release.
Without them, the tests are skipped.

```bash
# Install the gems
bundle exec appraisal integration install

# Run all integration tests
bundle exec appraisal integration rspec spec/integration

# Run specific framework
bundle exec appraisal integration rspec spec/integration/sinatra_spec.rb

# Run with the other supported versions of Rails
bundle exec appraisal integration-rails-8-0 rspec spec/integration/rails_spec.rb
bundle exec appraisal integration-rails-7-2 rspec spec/integration/rails_spec.rb
```

Set `INTEGRATION_LOG_LEVEL=debug` to see what OmniAuth logs.

## Framework-Specific Notes

### Roda + ROM

**Requirements**: latest version of Ruby, ROM 5.x, ROM-SQL 3.x

The Roda integration demonstrates:
- ROM's data mapper pattern (vs. ActiveRecord's active record pattern)
- Roda's plugin-based architecture
- In-memory SQLite database for testing
- ROM relations and repositories

**Files**:
- `spec/integration/roda_spec.rb` - Integration tests
- `spec/dummies/roda_app/app.rb` - Roda application
- `spec/dummies/roda_app/models/roda_identity.rb` - ROM-based identity model

### Hanami + ROM

**Requirements**: latest version of Ruby, ROM 5.x, Hanami 3.x

The Hanami integration demonstrates:
- Full-featured modern Ruby framework
- ROM as native data layer
- Clean architecture patterns
- In-memory SQLite database for testing

**Files**:
- `spec/integration/hanami_spec.rb` - Integration tests
- `spec/dummies/hanami_app/app.rb` - Hanami application
- `spec/dummies/hanami_app/models/hanami_identity.rb` - ROM-based identity model

### Rails + ActiveRecord

**Requirements**: latest version of Ruby, Rails 7.2+

The Rails integration demonstrates:
- Most common production use case
- ActiveRecord ORM (Rails default)
- Combustion for minimal Rails setup
- In-memory SQLite database for testing
- has_secure_password integration

**Files**:
- `spec/integration/rails_spec.rb` - Integration tests
- `spec/internal/` - Combustion Rails app structure
  - `config/routes.rb` - Rails routes
  - `config/database.yml` - Database configuration
  - `db/schema.rb` - Database schema
  - `app/models/user.rb` - ActiveRecord User model
  - `app/controllers/sessions_controller.rb` - Auth callbacks
- `spec/combustion_helper.rb` - Combustion initialization

Combustion automatically adapts to the Rails version being tested.
Integration tests run against Rails 7.2, 8.0, and 8.1.

## Notes

- Integration gemfile uses `require: false` to prevent auto-loading
- Each test will explicitly require only the framework it needs
