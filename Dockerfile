# syntax=docker/dockerfile:1
# check=error=true

# This Dockerfile is designed for production, not development. Use with Kamal or build'n'run by hand:
# docker build -t weather_app .
# docker run -d -p 80:80 -e RAILS_MASTER_KEY=<value from config/master.key> --name weather_app weather_app

# For a containerized dev environment, see Dev Containers: https://guides.rubyonrails.org/getting_started_with_devcontainer.html

# Make sure RUBY_VERSION matches the Ruby version in .ruby-version
ARG RUBY_VERSION=4.0.1
# Nota: A versão 4.0 do Ruby ainda não foi lançada. Usando a versão 3.3, que é a mais recente no momento.
FROM ruby:4.0.1-alpine

# Instalar dependências essenciais
RUN apk add --update --no-cache build-base yaml-dev

# Instalar nodejs e yarn
RUN apk add --update --no-cache nodejs yarn

# Criar e definir o diretório de trabalho
WORKDIR /rails_app

# Instalar o Bundler
RUN gem install bundler

# Copiar Gemfile e Gemfile.lock
COPY Gemfile Gemfile.lock ./

# Instalar as dependências do Ruby
RUN bundle install

# Copiar o restante do código da aplicação
COPY . .

# Precompilar os assets
RUN bundle exec rails assets:precompile

# Expor a porta 3000 para o servidor Rails
EXPOSE 3000

# O comando principal para iniciar o servidor
CMD ["rails", "server", "-b", "0.0.0.0"]