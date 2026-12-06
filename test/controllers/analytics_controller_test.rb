require "test_helper"

class AnalyticsControllerTest < ActionDispatch::IntegrationTest
  test "member is denied access to analytics" do
    sign_in users(:member)
    get analytics_url

    assert_redirected_to root_url
  end

  test "staff can view analytics and export SIGQ CSV" do
    sign_in users(:maintenance)

    get analytics_url

    assert_response :success
    assert_includes response.body, "SIGQ Maintenance Analytics"

    get analytics_export_url

    assert_response :success
    assert_includes response.content_type, "text/csv"
  end
end
