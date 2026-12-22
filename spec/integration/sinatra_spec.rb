# frozen_string_literal: true

if omniauth_identity_integration_enabled?("sinatra", "sequel")
  require "integration_helper"
  require_relative "../dummies/sinatra_app/app"

  RSpec.describe "Sinatra Integration", :integration, integration_framework: :sinatra do
    include Rack::Test::Methods

    def app
      Rack::Builder.new do
        run Dummy::App
      end
    end

    before do
      OmniAuth.config.logger = OmniAuthIdentity::IntegrationLogger.for(:sinatra)
    end

    it_behaves_like "omniauth identity integration", "sinatra" do
      let(:model) { Identity }
      # Sequel's create raises, which OmniAuth takes to the failure page instead of the form
      let(:rejection) { "Validation failed" }
    end
  end
end
