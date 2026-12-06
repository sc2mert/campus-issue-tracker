require "test_helper"

module Api
  module V1
    class ApiEndpointsTest < ActionDispatch::IntegrationTest
      test "issues index returns only public issues in JSON" do
        get api_v1_issues_url

        assert_response :success

        body = response.parsed_body
        ids = body["issues"].pluck("id")

        assert_includes ids, issues(:broken_projector).id
        assert_not_includes ids, issues(:internal_security_alert).id
        assert_equal 1, body.dig("meta", "current_page")
      end

      test "issues show returns 404 for internal or missing issue" do
        get api_v1_issue_url(issues(:broken_projector))

        assert_response :success
        assert_equal issues(:broken_projector).title, response.parsed_body.dig("issue", "title")

        get api_v1_issue_url(issues(:internal_security_alert))

        assert_response :not_found
      end

      test "metrics endpoint returns aggregated summary" do
        get api_v1_metrics_url

        assert_response :success

        body = response.parsed_body

        assert_equal 3, body.dig("summary", "total_issues")
        assert_kind_of Hash, body["by_status"]
        assert_kind_of Hash, body["by_category"]
      end
    end
  end
end
