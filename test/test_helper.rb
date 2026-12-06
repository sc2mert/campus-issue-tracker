unless ENV["DISABLE_SIMPLECOV"] == "1"
  require "simplecov"
  SimpleCov.start "rails" do
    skip "/test/"
    skip "/config/"
    skip "/db/"
    minimum_coverage 80
  end
end

ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

module ActiveSupport
  class TestCase
    parallelize(workers: 1)
    fixtures :all
  end
end

module ActionDispatch
  class IntegrationTest
    include Devise::Test::IntegrationHelpers
  end
end
