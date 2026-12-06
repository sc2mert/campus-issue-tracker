require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "valid member user" do
    user = users(:member)

    assert_predicate user, :valid?
    assert_not user.staff?
    assert_not user.can_triage?
    assert_equal "Campus Member", user.display_role
  end

  test "role helper methods" do
    assert_predicate users(:maintenance), :staff?
    assert_not users(:maintenance).can_triage?
    assert_predicate users(:dispatcher), :staff?
    assert_predicate users(:dispatcher), :can_triage?
    assert_predicate users(:admin), :staff?
    assert_predicate users(:admin), :can_triage?
  end

  test "entra_id users require @ipt.pt email domain" do
    user = User.new(
      name: "External User",
      email: "user@gmail.com",
      provider: "entra_id",
      uid: "ext-123"
    )

    assert_not user.valid?
    assert_includes user.errors[:email], "must be an @ipt.pt address"

    user.email = "faculty@ipt.pt"

    assert_predicate user, :valid?
  end

  test "from_omniauth finds or creates user" do
    auth = OmniAuth::AuthHash.new(
      provider: "entra_id",
      uid: "oid-999",
      info: { email: "new.prof@ipt.pt", name: "New Professor" }
    )

    assert_difference("User.count", 1) do
      created = User.from_omniauth(auth)

      assert_equal "new.prof@ipt.pt", created.email
      assert_equal "New Professor", created.name
      assert_equal "member", created.role
    end

    assert_no_difference("User.count") do
      existing = User.from_omniauth(auth)

      assert_equal "new.prof@ipt.pt", existing.email
    end
  end
end
