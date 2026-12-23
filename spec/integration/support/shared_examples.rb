# frozen_string_literal: true

# Registers and logs in the way that a visitor would, through the forms that the strategy serves, and
# with its default options. OmniAuth's test mode stays off, since it would bypass the strategy.
#
# The including block defines `model`, and `rejection` if a failed registration doesn't show the form again.
RSpec.shared_examples "omniauth identity integration" do |framework_name|
  let(:rejection) { "One or more fields were invalid" }
  let(:browser) { Capybara::Session.new(:rack_test, app) }

  describe "#{framework_name} integration", integration_framework: framework_name.to_sym do
    def register(name: "Bob Hope", email: "bob.hope@nbc.com", password: "secure_password_123", confirmation: password)
      browser.visit("/auth/identity/register")
      browser.fill_in("name", with: name)
      browser.fill_in("email", with: email)
      browser.fill_in("password", with: password)
      browser.fill_in("password_confirmation", with: confirmation)
      browser.click_button("Connect")
    end

    def log_in(login: "bob.hope@nbc.com", password: "secure_password_123")
      browser.visit("/auth/identity")
      browser.fill_in("auth_key", with: login)
      browser.fill_in("password", with: password)
      browser.click_button("Connect")
    end

    def expect_sign_in
      expect(browser.status_code).to eq(200)
      expect(JSON.parse(browser.text)).to eq("provider" => "identity", "uid" => model.locate(email: "bob.hope@nbc.com").uid)
    end

    def expect_failure
      expect(browser).to have_current_path("/auth/failure", ignore_query: true)
      expect(browser.status_code).to eq(401)
      expect(JSON.parse(browser.text)).to eq("error" => "invalid_credentials")
    end

    describe "registration flow" do
      it "is linked from the login form" do
        browser.visit("/auth/identity")
        browser.click_link("Create an Identity")

        expect(browser).to have_current_path("/auth/identity/register")
        expect(browser).to have_content("Register Identity")
      end

      it "creates and signs in a new user with valid credentials" do
        expect { register }.to change(model, :count).from(0).to(1)

        expect_sign_in
      end

      it "rejects registration with a missing password" do
        expect { register(password: "") }.not_to change(model, :count)

        expect(browser).to have_content(rejection)
      end

      it "rejects registration with a confirmation that doesn't match" do
        expect { register(confirmation: "different_password") }.not_to change(model, :count)

        expect(browser).to have_content(rejection)
      end

      it "rejects duplicate email registration" do
        register

        expect { register(name: "Bing Crosby") }.not_to change(model, :count)
        expect(browser).to have_content(rejection)
      end
    end

    describe "login flow" do
      before do
        register
        browser.reset!
      end

      it "authenticates with valid credentials" do
        log_in

        expect_sign_in
      end

      it "rejects invalid password" do
        log_in(password: "wrong_password")

        expect_failure
      end

      it "rejects non-existent user" do
        log_in(login: "nonexistent@example.com")

        expect_failure
      end
    end
  end
end
