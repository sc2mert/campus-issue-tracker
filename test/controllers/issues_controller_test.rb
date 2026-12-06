require "test_helper"

class IssuesControllerTest < ActionDispatch::IntegrationTest
  test "guest can view index and map with public issues only" do
    get issues_url

    assert_response :success
    assert_includes response.body, issues(:broken_projector).title
    assert_not_includes response.body, issues(:internal_security_alert).title

    get map_issues_url

    assert_response :success
  end

  test "guest is redirected when trying to report an issue" do
    get new_issue_url

    assert_redirected_to new_user_session_url
  end

  test "authenticated member can create an issue" do
    sign_in users(:member)

    assert_difference("Issue.count", 1) do
      post issues_url, params: {
        issue: {
          title: "Flickering hallway light",
          description: "Hallway ceiling fixture flashes continuously near elevator.",
          location: "2nd Floor Corridor",
          category: "maintenance",
          building_id: buildings(:building_a).id,
          public_visibility: true
        }
      }
    end

    assert_redirected_to issue_url(Issue.last)
  end

  test "invalid issue renders unprocessable content" do
    sign_in users(:member)

    assert_no_difference("Issue.count") do
      post issues_url, params: {
        issue: { title: "", description: "", location: "", building_id: buildings(:building_a).id }
      }
    end

    assert_response :unprocessable_content
  end

  test "member cannot access triage queue or export csv" do
    sign_in users(:member)

    get triage_issues_url

    assert_redirected_to root_url

    get export_issues_url

    assert_redirected_to root_url
  end

  test "dispatcher can access triage, assign, update status, and export csv" do
    sign_in users(:dispatcher)
    issue = issues(:broken_projector)

    get triage_issues_url

    assert_response :success

    patch assign_issue_url(issue), params: {
      issue: { assignee_id: users(:maintenance).id, priority: "critical" }
    }

    assert_redirected_to issue_url(issue)
    issue.reload

    assert_equal users(:maintenance).id, issue.assignee_id
    assert_equal "critical", issue.priority

    patch update_status_issue_url(issue), params: { issue: { status: "in_progress" } }

    assert_redirected_to issue_url(issue)
    assert_equal "in_progress", issue.reload.status

    get export_issues_url

    assert_response :success
    assert_includes response.content_type, "text/csv"
  end

  test "admin can delete an issue" do
    sign_in users(:admin)
    issue = issues(:ac_leak)

    assert_difference("Issue.count", -1) do
      delete issue_url(issue)
    end

    assert_redirected_to issues_url
  end
end
