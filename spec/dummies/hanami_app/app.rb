# frozen_string_literal: true

ENV["HANAMI_ENV"] ||= "test"

require "json"
require "hanami"
require "omniauth"

require_relative "models/hanami_identity"

module Dummy
  class HanamiApp < Hanami::App
    config.root = __dir__
    config.logger.stream = File::NULL

    # Session middleware
    config.middleware.use Rack::Session::Cookie,
      secret: ENV.fetch("HANAMI_SESSION_SECRET", "test_secret_key_for_hanami_integration_testing_omniauth_identity_min_64_chars"),
      key: "hanami.session"

    # OmniAuth middleware
    config.middleware.use OmniAuth::Builder do
      provider :identity,
        fields: %i[name email],
        model: HanamiIdentity
    end
  end

  class Routes < Hanami::Routes
    text = ->(body) { ->(_env) { [200, {"content-type" => "text/plain"}, [body]] } }
    json = ->(status, payload) { [status, {"content-type" => "application/json"}, [JSON.generate(payload)]] }

    # OmniAuth callback success
    callback = ->(env) { json.call(200, {provider: "identity", uid: env["omniauth.auth"]&.fetch("uid", nil)}) }

    root to: text.call("Hanami Dummy App")
    get "/health", to: text.call("ok")
    get "/auth/identity/callback", to: callback
    post "/auth/identity/callback", to: callback
    get "/auth/failure", to: ->(env) { json.call(401, {error: Rack::Request.new(env).params["message"] || "failure"}) }
  end
end

Hanami.boot
