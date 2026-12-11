require "rack/test"
require "rack/session/cookie"
require "securerandom"

RSpec.configure do |config|
  config.include Rack::Test::Methods
end
