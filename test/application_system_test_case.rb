require "test_helper"
require "capybara/selenium/driver"
require "capybara/selenium/driver_specializations/chrome_driver"

module ChromeStorageResetWorkaround
  def execute_cdp(cmd, **params)
    super
  rescue Selenium::WebDriver::Error::InvalidArgumentError
    raise unless cmd == "Storage.clearDataForOrigin" && params[:origin] == "*"

    @browser.manage.delete_all_cookies
  end
end

Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeStorageResetWorkaround)

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [1400, 1400]

  include Devise::Test::IntegrationHelpers
end
