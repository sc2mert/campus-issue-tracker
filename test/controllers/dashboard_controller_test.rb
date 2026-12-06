require "test_helper"

class DashboardControllerTest < ActionDispatch::IntegrationTest
  test "guest can view public campus dashboard" do
    get root_url

    assert_response :success
    assert_select "h1", /Campus Maintenance/
    assert_includes response.body, issues(:broken_projector).title
    assert_not_includes response.body, issues(:internal_security_alert).title
  end
end
