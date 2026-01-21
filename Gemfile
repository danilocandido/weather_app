source "https://rubygems.org"

gem "rails", "~> 8.1.0"
gem "propshaft"
gem "puma", ">= 5.0"
gem "importmap-rails"
gem "turbo-rails"
gem "stimulus-rails"
gem "jbuilder"
gem "tzinfo-data"
gem "bootsnap", require: false
gem "thruster", require: false

gem "redis-rails"

group :development, :test do
  gem "debug", platforms: %i[ mri windows ], require: "debug/prelude"
  gem 'rspec-rails', '~> 8.0.0'
  gem 'timecop', '~> 0.9.10'
  gem 'vcr', '~> 6.4'
  gem 'webmock', '~> 3.26', '>= 3.26.1'
  gem "bundler-audit", require: false
  gem "rubocop-rails-omakase", require: false
end

group :development do
  # Use console on exceptions pages [https://github.com/rails/web-console]
  gem "web-console"
end
