require "test_helper"

class CommentTest < ActiveSupport::TestCase
  test "member cannot create internal work notes" do
    comment = Comment.new(
      issue: issues(:broken_projector),
      user: users(:member),
      internal: true,
      body: "Attempted internal note"
    )

    assert_not comment.valid?
    assert_predicate comment.errors[:internal], :any?
  end

  test "staff can create internal work notes" do
    comment = Comment.new(
      issue: issues(:broken_projector),
      user: users(:maintenance),
      internal: true,
      body: "Spare bulb replaced during inspection."
    )

    assert_predicate comment, :valid?
  end
end
