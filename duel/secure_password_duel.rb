# frozen_string_literal: true

require_relative "duel_helper"

# OmniAuth::Identity::SecurePassword's check of a password against a
# stored digest (made at BCrypt's minimum cost, in duel_helper.rb).

duel "password: authenticate the right password" do
  once { @identity = DuelIdentity.new(password_digest: DUEL_DIGEST) }
  @identity.authenticate(DUEL_PASSWORD)
end

duel "password: reject a wrong password" do
  once { @identity = DuelIdentity.new(password_digest: DUEL_DIGEST) }
  @identity.authenticate("wrong password")
end
