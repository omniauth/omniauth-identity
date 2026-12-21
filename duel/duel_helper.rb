# frozen_string_literal: true

# Shared fixtures for omniauth-identity's Duel benchmarks.
#
# Password digests are made with BCrypt directly, at its minimum cost, so
# both versions check the same digest, and a check takes well under a
# millisecond. The identity model is an in-memory one built on the
# library's own mixins, so the benchmarks measure omniauth-identity's
# code rather than a database's.

require "bcrypt"
require "rack"

DUEL_EMAIL = "duel@example.com"
DUEL_PASSWORD = "correct horse battery staple"
DUEL_DIGEST = BCrypt::Password.create(DUEL_PASSWORD, cost: BCrypt::Engine::MIN_COST).to_s.freeze

# An identity model that keeps its records in a Hash, keyed by email.
class DuelIdentity
  include OmniAuth::Identity::Model
  include OmniAuth::Identity::SecurePassword

  attr_accessor :id, :email, :name, :first_name, :last_name, :nickname, :password_digest

  has_secure_password(validations: false)

  RECORDS = {}

  class << self
    def locate(conditions)
      RECORDS[conditions["email"]]
    end
  end

  # omniauth-identity's attribute filtering passes the attributes on as a Hash.
  def initialize(attributes = {})
    attributes.each { |name, value| public_send(:"#{name}=", value) }
  end
end

DuelIdentity::RECORDS[DUEL_EMAIL] = DuelIdentity.new(
  id: 1,
  email: DUEL_EMAIL,
  name: "Duel Identity",
  password_digest: DUEL_DIGEST
)

# A Rack app with the Identity strategy in front of an app that answers 200.
def duel_identity_app
  Rack::Builder.app do
    use OmniAuth::Strategies::Identity, model: DuelIdentity, enable_registration: true
    run ->(_env) { [200, {"content-type" => "text/plain"}, ["OK"]] }
  end
end

# A fresh Rack env for each request, as the strategy writes to it.
def duel_env(method, path, params = nil)
  env = Rack::MockRequest.env_for(path, method: method, params: params)
  env["rack.session"] = {}
  env
end
