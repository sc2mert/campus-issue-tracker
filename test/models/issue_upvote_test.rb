require "test_helper"

class IssueUpvoteTest < ActiveSupport::TestCase
  test "prevents duplicate upvote by same user on same issue" do
    duplicate = IssueUpvote.new(
      issue: issues(:broken_projector),
      user: users(:other_member)
    )

    assert_not duplicate.valid?
    assert_predicate duplicate.errors[:user_id], :any?
  end

  test "updates issue upvotes_count counter cache" do
    issue = issues(:ac_leak)
    assert_difference -> { issue.reload.upvotes_count }, 1 do
      IssueUpvote.create!(issue: issue, user: users(:member))
    end
  end
end
