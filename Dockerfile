ARG RUBY_VERSION=4.0.1
FROM ruby:4.0.1-alpine

RUN apk add --update --no-cache build-base yaml-dev
RUN apk add --update --no-cache nodejs yarn
WORKDIR /rails_app
RUN gem install bundler

COPY Gemfile Gemfile.lock ./
RUN bundle install
COPY . .


RUN bundle exec rails assets:precompile


EXPOSE 3000 


CMD ["rails", "server", "-b", "0.0.0.0"]