# frozen_string_literal: true

if omniauth_identity_integration_enabled?("hanami", "hanami-router", "rom-sql")
  require "integration_helper"
  require "rom"
  require "rom-sql"

  require_relative "../dummies/hanami_app/app"

  RSpec.describe "Hanami Integration", :integration, integration_framework: :hanami do
    include Rack::Test::Methods

    def app
      Rack::Builder.new do
        run Hanami.app
      end
    end

    before do
      OmniAuth.config.logger = OmniAuthIdentity::IntegrationLogger.for(:hanami)
    end

    it_behaves_like "omniauth identity integration", "hanami" do
      let(:model) { HanamiIdentity }
    end

    describe "ROM-specific features" do
      it "uses ROM container and relations" do
        # Verify ROM container is properly configured
        expect(HANAMI_ROM_CONTAINER).to be_a(ROM::Container)
        expect(HANAMI_ROM_CONTAINER.relations[:hanami_identities]).not_to be_nil
      end

      it "creates identities with ROM commands" do
        identity = HanamiIdentity.create(
          name: "ROM Test",
          email: "rom@example.com",
          password: "test_password_123",
          password_confirmation: "test_password_123"
        )

        expect(identity).to be_a(HanamiIdentity)
        expect(identity.name).to eq("ROM Test")
        expect(identity.email).to eq("rom@example.com")
        expect(identity.uid).not_to be_nil
      end

      it "locates identities through ROM adapter" do
        HanamiIdentity.create(
          name: "Locate Test",
          email: "locate@example.com",
          password: "test_password_123",
          password_confirmation: "test_password_123"
        )

        identity = HanamiIdentity.locate(email: "locate@example.com")
        expect(identity).to be_a(HanamiIdentity)
        expect(identity.name).to eq("Locate Test")
        expect(identity.email).to eq("locate@example.com")
      end

      it "authenticates identities with BCrypt" do
        HanamiIdentity.create(
          name: "Auth Test",
          email: "auth@example.com",
          password: "test_password_123",
          password_confirmation: "test_password_123"
        )

        identity = HanamiIdentity.locate(email: "auth@example.com")
        expect(identity.authenticate("test_password_123")).to be_truthy
        expect(identity.authenticate("wrong_password")).to be_falsey
      end

      it "stores timestamps" do
        identity = HanamiIdentity.create(
          name: "Timestamp Test",
          email: "timestamp@example.com",
          password: "test_password_123",
          password_confirmation: "test_password_123"
        )

        expect(identity[:created_at]).to be_a(Time)
        expect(identity[:updated_at]).to be_a(Time)
        expect(identity[:created_at]).to be_within(1).of(Time.now)
      end

      it "enforces unique email constraint" do
        HanamiIdentity.create(
          name: "First User",
          email: "duplicate@example.com",
          password: "password123",
          password_confirmation: "password123"
        )

        duplicate = HanamiIdentity.create(
          name: "Second User",
          email: "duplicate@example.com",
          password: "password456",
          password_confirmation: "password456"
        )

        expect(duplicate.persisted?).to be false
      end
    end

    describe "Hanami routing" do
      it "handles root route" do
        get "/"
        expect(last_response).to be_ok
        expect(last_response.body).to eq("Hanami Dummy App")
      end

      it "handles health check" do
        get "/health"
        expect(last_response).to be_ok
        expect(last_response.body).to eq("ok")
      end

      it "handles auth callback routes with JSON responses" do
        HanamiIdentity.create(
          name: "Callback Test",
          email: "callback@example.com",
          password: "test_password_123",
          password_confirmation: "test_password_123"
        )

        post "/auth/identity/callback",
          {
            auth_key: "callback@example.com",
            password: "test_password_123"
          },
          {"HTTP_HOST" => "example.org", "rack.url_scheme" => "http"}

        expect(last_response).to be_ok
        expect(JSON.parse(last_response.body)).to eq("provider" => "identity", "uid" => HanamiIdentity.locate(email: "callback@example.com").uid)
      end
    end
  end
end
