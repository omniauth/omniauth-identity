# frozen_string_literal: true

require "logger"
require_relative "duel_helper"

# OmniAuth::Strategies::Identity, through Rack, as an app serves it.
#
# A failed sign-in logs through OmniAuth's logger, so the file silences
# it while these benchmarks run, and puts it back afterwards.
setup do
  @logger = OmniAuth.config.logger
  OmniAuth.config.logger = Logger.new(nil)
end
teardown { OmniAuth.config.logger = @logger }

duel "strategy: render the login form" do |n|
  once { @app = duel_identity_app }
  envs = untimed { Array.new(n) { duel_env("GET", "/auth/identity") } }
  envs.each { |env| @app.call(env) }
end

duel "strategy: render the registration form" do |n|
  once { @app = duel_identity_app }
  envs = untimed { Array.new(n) { duel_env("GET", "/auth/identity/register") } }
  envs.each { |env| @app.call(env) }
end

duel "strategy: sign in" do |n|
  once do
    @app = duel_identity_app
    @params = {"auth_key" => DUEL_EMAIL, "password" => DUEL_PASSWORD}
  end
  envs = untimed { Array.new(n) { duel_env("POST", "/auth/identity/callback", @params) } }
  envs.each { |env| @app.call(env) }
end

duel "strategy: reject a wrong password" do |n|
  once do
    @app = duel_identity_app
    @params = {"auth_key" => DUEL_EMAIL, "password" => "wrong password"}
  end
  envs = untimed { Array.new(n) { duel_env("POST", "/auth/identity/callback", @params) } }
  envs.each { |env| @app.call(env) }
end
