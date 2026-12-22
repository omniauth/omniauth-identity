# frozen_string_literal: true

if omniauth_identity_sqlite3_enabled? && omniauth_identity_bundled_gem?("sequel")
  # Bugfixes
  # JRuby needed an explicit "require 'logger'" for Rails < 7.1
  # See: https://github.com/rails/rails/issues/54260#issuecomment-2594650047
  # Placing above omniauth because it is a dependency of omniauth,
  #   which is undeclared in older versions.
  require "logger"

  require_relative "../../../../spec_orms/support/rspec_config/sequel"

  RSpec.describe(OmniAuth::Identity::Models::Sequel, :sqlite3) do
    before do
      # Use create_table? so this is idempotent and safe to run before each example.
      DB.create_table?(:sequel_test_identities) do
        primary_key :id
        String :email, null: false
        String :password_digest, null: false
      end

      sequel_test_identity = Class.new(Sequel::Model(DB[:sequel_test_identities])) do
        include OmniAuth::Identity::Models::Sequel

        auth_key :email
      end
      stub_const("SequelTestIdentity", sequel_test_identity)
    end

    describe "model", type: :model do
      let(:model_klass) { SequelTestIdentity }

      include_context "with persistable model"

      describe "::locate" do
        it "delegates to the where query method" do
          args = {email: "open faced", category: "sandwiches"}
          allow(model_klass).to(receive(:where).with(args).and_return(["wakka"]))
          expect(model_klass.locate(args)).to(eq("wakka"))
        end

        it "finds a record by a String key, as in the strategy's default locate_conditions" do
          email = "sequel-locate-#{SecureRandom.hex(4)}@example.com"
          identity = model_klass.create(email: email, password: DEFAULT_PASSWORD, password_confirmation: DEFAULT_PASSWORD)

          expect(model_klass.locate({model_klass.auth_key => email})).to(eq(identity))
          expect(model_klass.locate({model_klass.auth_key => "other-#{email}"})).to(be_nil)
        end

        it "takes conditions that aren't a Hash" do
          email = "sequel-locate-#{SecureRandom.hex(4)}@example.com"
          identity = model_klass.create(email: email, password: DEFAULT_PASSWORD, password_confirmation: DEFAULT_PASSWORD)

          expect(model_klass.locate(Sequel[:email] =~ email)).to(eq(identity))
        end
      end

      describe "::auth_key=" do
        it "sets the auth key and validates its uniqueness" do
          model_klass.auth_key = :email
          expect(model_klass.auth_key).to(eq("email"))

          email = "sequel-unique-#{SecureRandom.hex(4)}@example.com"
          model_klass.new(email: email, password: DEFAULT_PASSWORD, password_confirmation: DEFAULT_PASSWORD).save
          duplicate = model_klass.new(email: email, password: DEFAULT_PASSWORD, password_confirmation: DEFAULT_PASSWORD)

          expect(duplicate).not_to(be_valid)
          expect(duplicate.errors[:email]).to(include("is already taken"))
        end
      end

      describe "#persisted?" do
        it "is false before saving and true after" do
          email = "sequel-persisted-#{SecureRandom.hex(4)}@example.com"
          instance = model_klass.new(email: email, password: DEFAULT_PASSWORD, password_confirmation: DEFAULT_PASSWORD)

          expect(instance.persisted?).to(be(false))
          instance.save
          expect(instance.persisted?).to(be(true))
        end
      end

      describe "saving a stored identity" do
        let(:email) { "sequel-save-#{SecureRandom.hex(4)}@example.com" }
        let(:identity) { model_klass.create(email: email, password: DEFAULT_PASSWORD, password_confirmation: DEFAULT_PASSWORD) }

        it "takes Sequel's options" do
          identity.email = "new-#{email}"
          identity.save(columns: [:email], raise_on_failure: false)

          expect(model_klass[identity.id].email).to(eq("new-#{email}"))
        end

        it "works through #save_changes" do
          identity.email = "new-#{email}"
          identity.save_changes

          expect(model_klass[identity.id].email).to(eq("new-#{email}"))
        end

        it "works through #update" do
          identity.update(email: "new-#{email}")

          expect(model_klass[identity.id].email).to(eq("new-#{email}"))
        end
      end
    end
  end
end
