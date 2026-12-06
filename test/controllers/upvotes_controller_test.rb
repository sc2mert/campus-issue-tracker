require "test_helper"

class UpvotesControllerTest < ActionDispatch::IntegrationTest
  test "authenticated user can upvote and remove upvote" do
    sign_in users(:member)
    issue = issues(:ac_leak)

    assert_difference -> { issue.reload.upvotes_count }, 1 do
      post issue_upvote_url(issue)
    end

    assert_difference -> { issue.reload.upvotes_count }, -1 do
      delete issue_upvote_url(issue)
    end
  end

  test "guest cannot upvote" do
    post issue_upvote_url(issues(:broken_projector))

    assert_redirected_to new_user_session_url
  end
end
