# frozen_string_literal: true

if omniauth_identity_sqlite3_enabled? && omniauth_identity_bundled_gem?("rom", "rom-sql", "sequel")
  require_relative "../../../../spec_orms/support/rspec_config/rom"

  RSpec.describe(OmniAuth::Identity::Models::Rom, :sqlite3) do
    before do
      ROM_DB.drop_table?(:rom_test_identities)
      ROM_DB.drop_table?(:rom_test_owners)

      ROM_DB.create_table(:rom_test_identities) do
        primary_key :id
        String :email, null: false
        String :password_digest, null: false
        String :pwd_hash
        # Add the login column to support tests that use a non-standard auth_key
        String :login
        Integer :owner_id
      end

      ROM_DB.create_table(:rom_test_owners) do
        primary_key :id
        String :name, null: false
      end
    end

    describe "model", type: :model do
      let(:model_klass) { RomTestIdentity }

      include_context "model with class methods"

      describe "::locate" do
        it "finds a record by auth key" do
          # Insert test data
          identity_data = {email: "test@example.com", password_digest: BCrypt::Password.create("password")}
          ROM_CONTAINER.relations[:rom_test_identities].insert(identity_data)

          located = model_klass.locate("test@example.com")
          expect(located).to(be_a(RomTestIdentity))
          expect(located.email).to(eq("test@example.com"))
        end

        it "finds a record by custom auth key (login) when auth_key is set to :login" do
          # Temporarily switch the auth key to :login using the public Model.auth_key API
          original = model_klass.auth_key
          model_klass.auth_key(:login)

          begin
            # Insert test data using the login field
            identity_data = {login: "bob", email: "bob@example.com", password_digest: BCrypt::Password.create("secret")}
            ROM_CONTAINER.relations[:rom_test_identities].insert(identity_data)

            located = model_klass.locate("bob")
            expect(located).to(be_a(RomTestIdentity))
            expect(located.login).to(eq("bob"))
          ensure
            # Restore original auth_key to avoid leaking state between tests
            model_klass.auth_key(original)
          end
        end

        it "returns nil if not found" do
          located = model_klass.locate("nonexistent@example.com")
          expect(located).to(be_nil)
        end

        it "returns nil without querying when the conditions have no auth key" do
          allow(model_klass).to(receive(:rom_container).and_call_original)

          expect(model_klass.locate({"login" => "bob"})).to(be_nil)
          expect(model_klass).not_to(have_received(:rom_container))
        end
      end

      describe "::rom_container" do
        it "returns a container that is not callable as it is" do
          container = Object.new
          klass = Class.new do
            include OmniAuth::Identity::Models::Rom

            rom_container container
          end

          expect(klass.rom_container).to(equal(container))
        end
      end

      describe "::authenticate" do
        it "authenticates with correct password" do
          # Insert test data
          password_digest = BCrypt::Password.create("password")
          identity_data = {email: "test@example.com", password_digest: password_digest}
          ROM_CONTAINER.relations[:rom_test_identities].insert(identity_data)

          authenticated = model_klass.authenticate({email: "test@example.com"}, "password")
          expect(authenticated).to(be_a(RomTestIdentity))
          expect(authenticated.email).to(eq("test@example.com"))
        end

        it "authenticates with custom auth_key (login) when auth_key is set to :login" do
          original = model_klass.auth_key
          model_klass.auth_key(:login)

          begin
            # Insert test data using login field
            password_digest = BCrypt::Password.create("password")
            identity_data = {login: "bob", email: "bob@example.com", password_digest: password_digest}
            ROM_CONTAINER.relations[:rom_test_identities].insert(identity_data)

            authenticated = model_klass.authenticate({login: "bob"}, "password")
            expect(authenticated).to(be_a(RomTestIdentity))
            expect(authenticated.login).to(eq("bob"))
          ensure
            model_klass.auth_key(original)
          end
        end

        it "returns false with incorrect password" do
          # Insert test data
          password_digest = BCrypt::Password.create("password")
          identity_data = {email: "test@example.com", password_digest: password_digest}
          ROM_CONTAINER.relations[:rom_test_identities].insert(identity_data)

          authenticated = model_klass.authenticate({email: "test@example.com"}, "wrong")
          expect(authenticated).to(be(false))
        end

        it "returns false when the stored digest is not a valid bcrypt hash" do
          identity_data = {email: "test@example.com", password_digest: "not-a-bcrypt-hash"}
          ROM_CONTAINER.relations[:rom_test_identities].insert(identity_data)

          authenticated = model_klass.authenticate({email: "test@example.com"}, "password")
          expect(authenticated).to(be(false))
        end

        it "returns false when the identity has no stored digest" do
          identity = model_klass.new({id: 1, email: "test@example.com"})

          expect(identity.authenticate("password")).to(be(false))
        end

        it "returns false for non-existent user" do
          authenticated = model_klass.authenticate({email: "nonexistent@example.com"}, "password")
          expect(authenticated).to(be(false))
        end
      end

      describe "owner_relation_name" do
        it "loads associated owner data when owner_relation_name is configured" do
          # Set up owner_relation_name
          model_klass.owner_relation_name(:rom_test_owners)

          # Insert owner data
          owner_data = {name: "John Doe"}
          owner_id = ROM_CONTAINER.relations[:rom_test_owners].insert(owner_data)

          # Insert identity data with owner_id
          identity_data = {email: "test@example.com", password_digest: BCrypt::Password.create("password"), owner_id: owner_id}
          ROM_CONTAINER.relations[:rom_test_identities].insert(identity_data)

          located = model_klass.locate("test@example.com")
          expect(located).to(be_a(RomTestIdentity))
          expect(located.email).to(eq("test@example.com"))
          expect(located.name).to(eq("John Doe"))
          expect(located.owner).to(eq({id: owner_id, name: "John Doe"}))
        end
      end

      describe "instance accessors" do
        it "exposes the ROM tuple, owner id, and info hash" do
          owner_id = ROM_CONTAINER.relations[:rom_test_owners].insert(name: "Jane Doe")
          identity_data = {email: "jane@example.com", password_digest: BCrypt::Password.create("password"), owner_id: owner_id}
          ROM_CONTAINER.relations[:rom_test_identities].insert(identity_data)

          located = model_klass.locate("jane@example.com")
          expect(located[:email]).to(eq("jane@example.com"))
          expect(located.owner_id).to(eq(owner_id))
          expect(located.to_hash).to(eq(located.info))
          expect(located.to_hash["email"]).to(eq("jane@example.com"))
        end
      end

      describe "#name" do
        it "is the identity's own name when it has one and no owner" do
          identity = model_klass.new({id: 1, email: "jane@example.com", name: "Jane Doe"})

          expect(identity.name).to(eq("Jane Doe"))
          expect(identity.info).to(eq("email" => "jane@example.com", "name" => "Jane Doe"))
        end

        it "prefers the owner's name" do
          identity = model_klass.new({id: 1, email: "jane@example.com", name: "Jane Doe"}, {name: "Owner"})

          expect(identity.name).to(eq("Owner"))
        end

        it "falls back to the email for a ROM::Struct without a name" do
          struct = Class.new(ROM::Struct) do
            attribute :id, ROM::Types::Integer
            attribute :email, ROM::Types::String
          end
          identity = model_klass.new(struct.new(id: 1, email: "jane@example.com"))

          expect(identity.name).to(eq("jane@example.com"))
        end
      end

      describe "#uid" do
        it "is the tuple's id as a String, as in the other adapters" do
          expect(model_klass.new({id: 1, email: "test@example.com"}).uid).to(eq("1"))
        end

        it "is nil for an identity without an id" do
          expect(model_klass.new({email: "test@example.com"}).uid).to(be_nil)
        end
      end

      describe "#persisted?" do
        it "is true for a stored identity" do
          ROM_CONTAINER.relations[:rom_test_identities].insert(email: "test@example.com", password_digest: "digest")

          expect(model_klass.locate("test@example.com")).to(be_persisted)
        end

        it "is false for an identity without an id" do
          expect(model_klass.new({email: "test@example.com"})).not_to(be_persisted)
        end
      end

      describe "with the strategy" do
        let(:app) do
          identity_model = model_klass
          Rack::Builder.app do
            use Rack::Session::Cookie, secret: SecureRandom.hex(32)
            use OmniAuth::Strategies::Identity, model: identity_model, fields: [:email]
            run ->(env) { [200, {}, [env["omniauth.auth"].uid]] }
          end
        end

        it "logs in" do
          id = ROM_CONTAINER.relations[:rom_test_identities].insert(email: "test@example.com", password_digest: BCrypt::Password.create("password"))

          post "/auth/identity/callback", {auth_key: "test@example.com", password: "password"}

          expect(last_response.status).to(eq(200))
          expect(last_response.body).to(eq(id.to_s))
        end

        it "signs in after registration, when the app defines create" do
          allow(model_klass).to(receive(:create)) { |attributes| model_klass.new({id: 7, email: attributes[:email]}) }

          post "/auth/identity/register", {email: "test@example.com", password: "password", password_confirmation: "password"}

          expect(last_response.status).to(eq(200))
          expect(last_response.body).to(eq("7"))
        end

        it "shows the form again when create returns an identity without an id" do
          allow(model_klass).to(receive(:create)) { |attributes| model_klass.new({email: attributes[:email]}) }

          post "/auth/identity/register", {email: "test@example.com", password: "password", password_confirmation: "password"}

          expect(last_response.body).to(include("One or more fields were invalid"))
        end
      end

      describe "#inspect" do
        it "filters password-related attributes from nested ROM identity data" do
          password_digest = BCrypt::Password.create("password")
          identity_data = {email: "test@example.com", password_digest: password_digest}
          ROM_CONTAINER.relations[:rom_test_identities].insert(identity_data)

          inspected = model_klass.locate("test@example.com").inspect

          expect(inspected).to include("test@example.com")
          expect(inspected).not_to include(password_digest)
          expect(inspected).to match(/password_digest(?::|=>)\s*\[FILTERED\]/)
        end
      end
    end
  end
end
