require "test_helper"

class CommentPolicyTest < ActiveSupport::TestCase
  test "scope hides internal notes from members and guests" do
    issue = issues(:broken_projector)
    public_comment = comments(:public_comment)
    staff_note = comments(:staff_note)

    member_comments = CommentPolicy::Scope.new(users(:member), issue.comments).resolve

    assert_includes member_comments, public_comment
    assert_not_includes member_comments, staff_note

    staff_comments = CommentPolicy::Scope.new(users(:maintenance), issue.comments).resolve

    assert_includes staff_comments, staff_note
  end

  test "internal comment creation requires staff" do
    internal = Comment.new(issue: issues(:broken_projector), internal: true, body: "Internal")

    assert_not CommentPolicy.new(users(:member), internal).create?
    assert_predicate CommentPolicy.new(users(:maintenance), internal), :create?
  end
end
