require "test_helper"

class CommentsControllerTest < ActionDispatch::IntegrationTest
  test "member can post a public comment but not an internal note" do
    sign_in users(:member)
    issue = issues(:broken_projector)

    assert_difference("Comment.count", 1) do
      post issue_comments_url(issue), params: {
        comment: { body: "This also affects HDMI port 2.", internal: true }
      }
    end

    assert_not Comment.last.internal?
    assert_redirected_to issue_url(issue)
  end

  test "maintenance staff can post internal work notes" do
    sign_in users(:maintenance)
    issue = issues(:broken_projector)

    assert_difference("Comment.count", 1) do
      post issue_comments_url(issue), params: {
        comment: { body: "Ordered spare HDMI matrix switch.", internal: true }
      }
    end

    assert_predicate Comment.last, :internal?
    assert_redirected_to issue_url(issue)
  end

  test "author can delete own comment" do
    sign_in users(:other_member)
    comment = comments(:public_comment)

    assert_difference("Comment.count", -1) do
      delete issue_comment_url(comment.issue, comment)
    end
  end
end
