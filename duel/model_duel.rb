# frozen_string_literal: true

require_relative "duel_helper"

# OmniAuth::Identity::Model, as the strategy calls it on every sign-in.

duel "model: authenticate a valid password" do
  once { @conditions = {"email" => DUEL_EMAIL} }
  DuelIdentity.authenticate(@conditions, DUEL_PASSWORD)
end

duel "model: reject a wrong password" do
  once { @conditions = {"email" => DUEL_EMAIL} }
  DuelIdentity.authenticate(@conditions, "wrong password")
end

duel "model: reject an unknown login" do
  once { @conditions = {"email" => "nobody@example.com"} }
  DuelIdentity.authenticate(@conditions, DUEL_PASSWORD)
end

duel "model: info with a name" do
  once { @identity = DuelIdentity.new(id: 1, email: DUEL_EMAIL, name: "Duel Identity") }
  @identity.info
end

duel "model: info from first and last names" do
  once { @identity = DuelIdentity.new(id: 1, email: DUEL_EMAIL, first_name: "Duel", last_name: "Identity") }
  @identity.info
end

duel "model: uid and auth_key" do
  once { @identity = DuelIdentity::RECORDS.fetch(DUEL_EMAIL) }
  @identity.uid
  @identity.auth_key
end
