# frozen_string_literal: true

RSpec.describe OmniAuth::Identity::SecurePassword do
  it "extends with the class methods if it does not have the method" do
    klass = Class.new
    expect(klass).to receive(:extend).with(OmniAuth::Identity::SecurePassword::ClassMethods)
    klass.include described_class
  end

  it "does not extend if the method is already defined" do
    klass = Class.new do
      class << self
        def has_secure_password
        end
      end
    end
    expect(klass).not_to receive(:extend)
    klass.include described_class
  end

  it "responds to has_secure_password afterwards" do
    klass_without = Class.new
    klass_without.include described_class
    expect(klass_without).to respond_to(:has_secure_password)

    klass_with = Class.new do
      class << self
        def has_secure_password
        end
      end
    end
    klass_with.include described_class
    expect(klass_with).to respond_to(:has_secure_password)
  end

  it "stores and authenticates a password digest" do
    klass = Class.new do
      include OmniAuth::Identity::SecurePassword

      attr_accessor :password_digest

      has_secure_password(validations: false)
    end

    instance = klass.new
    instance.password = "correct horse battery staple"

    expect(instance.password).to eq("correct horse battery staple")
    expect(instance.password_digest).to be_a(String)
    expect(instance.authenticate("wrong")).to be(false)
    expect(instance.authenticate("correct horse battery staple")).to be(instance)
  end

  it "does not replace the digest for an empty password" do
    klass = Class.new do
      include OmniAuth::Identity::SecurePassword

      attr_accessor :password_digest

      has_secure_password(validations: false)
    end

    instance = klass.new
    instance.password = "secret"
    digest = instance.password_digest
    instance.password = ""

    expect(instance.password).to eq("secret")
    expect(instance.password_digest).to equal(digest)
  end

  it "adds Active Model validations when requested" do
    require "active_model"

    klass = stub_const("ValidationTestClass", Class.new)
    klass.include ActiveModel::Validations
    klass.include described_class
    klass.send(:attr_accessor, :password_digest) # attr_accessor is private before Ruby 2.5
    klass.has_secure_password

    instance = klass.new
    expect(instance).not_to be_valid
    expect(instance.errors[:password]).to include("can't be blank")
  end

  it "clears the digest when the password is nil" do
    klass = Class.new do
      include OmniAuth::Identity::SecurePassword

      attr_accessor :password_digest

      has_secure_password(validations: false)
    end

    instance = klass.new
    instance.password = "secret"
    instance.password = nil

    expect(instance.password_digest).to be_nil
  end

  it "warns and re-raises when bcrypt cannot be loaded" do
    klass = Class.new { include OmniAuth::Identity::SecurePassword }
    allow(klass).to receive(:warn)
    allow(klass).to receive(:require).and_call_original
    allow(klass).to receive(:require).with("bcrypt").and_raise(LoadError)

    expect { klass.has_secure_password(validations: false) }.to raise_error(LoadError)
    expect(klass).to have_received(:warn).with(/bcrypt installed/)
  end

  it "warns and re-raises when active_model cannot be loaded" do
    hide_const("ActiveModel")
    klass = Class.new { include OmniAuth::Identity::SecurePassword }
    allow(klass).to receive(:warn)
    allow(klass).to receive(:require).and_call_original
    allow(klass).to receive(:require).with("active_model").and_raise(LoadError)

    expect { klass.has_secure_password }.to raise_error(LoadError)
    expect(klass).to have_received(:warn).with(/active_model installed/)
  end

  it "uses the default bcrypt cost when ActiveModel::SecurePassword is not loaded" do
    hide_const("ActiveModel::SecurePassword")
    klass = Class.new do
      include OmniAuth::Identity::SecurePassword

      attr_accessor :password_digest

      has_secure_password(validations: false)
    end
    allow(BCrypt::Password).to receive(:create).and_call_original

    klass.new.password = "secret"

    expect(BCrypt::Password).to have_received(:create).with("secret", cost: BCrypt::Engine.cost)
  end

  it "uses the minimum bcrypt cost when ActiveModel::SecurePassword asks for it" do
    require "active_model"
    allow(ActiveModel::SecurePassword).to receive(:min_cost).and_return(true)
    klass = Class.new do
      include OmniAuth::Identity::SecurePassword

      attr_accessor :password_digest

      has_secure_password(validations: false)
    end
    allow(BCrypt::Password).to receive(:create).and_call_original

    klass.new.password = "secret"

    expect(BCrypt::Password).to have_received(:create).with("secret", cost: BCrypt::Engine::MIN_COST)
  end

  it "defines only an attribute-specific authenticate method for other attributes" do
    klass = Class.new do
      include OmniAuth::Identity::SecurePassword

      attr_accessor :recovery_password_digest

      has_secure_password(:recovery_password, validations: false)
    end

    instance = klass.new
    instance.recovery_password = "secret"

    expect(instance.authenticate_recovery_password("secret")).to be(instance)
    expect(instance).not_to respond_to(:authenticate)
  end

  it "treats an unset minimum bcrypt cost as false" do
    original = described_class.min_cost
    begin
      described_class.min_cost = nil
      expect(described_class.min_cost).to be(false)
    ensure
      described_class.min_cost = original
    end
  end

  it "tracks minimum bcrypt cost configuration" do
    begin
      described_class.min_cost = true
      expect(described_class.min_cost).to be(true)
    ensure
      described_class.min_cost = false
    end
  end
end
