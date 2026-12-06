require "test_helper"

class IssuePolicyTest < ActiveSupport::TestCase
  test "scope hides non-public issues from guests and non-owner members" do
    internal_issue = issues(:internal_security_alert)
    public_issue = issues(:broken_projector)

    guest_scope = IssuePolicy::Scope.new(nil, Issue).resolve

    assert_includes guest_scope, public_issue
    assert_not_includes guest_scope, internal_issue

    member_scope = IssuePolicy::Scope.new(users(:member), Issue).resolve

    assert_not_includes member_scope, internal_issue

    staff_scope = IssuePolicy::Scope.new(users(:maintenance), Issue).resolve

    assert_includes staff_scope, internal_issue
  end

  test "update and destroy permissions follow role and ownership rules" do
    open_issue = issues(:broken_projector)
    in_progress_issue = issues(:ac_leak)

    assert_predicate IssuePolicy.new(users(:member), open_issue), :update?
    assert_not IssuePolicy.new(users(:other_member), open_issue).update?
    assert_not IssuePolicy.new(users(:member), in_progress_issue).update?
    assert_predicate IssuePolicy.new(users(:maintenance), in_progress_issue), :update?
    assert_predicate IssuePolicy.new(users(:admin), in_progress_issue), :destroy?
    assert_not IssuePolicy.new(users(:dispatcher), in_progress_issue).destroy?
  end

  test "triage, assign, and export permissions" do
    issue = issues(:broken_projector)

    assert_not IssuePolicy.new(users(:member), issue).triage?
    assert_predicate IssuePolicy.new(users(:maintenance), issue), :triage?
    assert_not IssuePolicy.new(users(:maintenance), issue).assign?
    assert_predicate IssuePolicy.new(users(:dispatcher), issue), :assign?
    assert_predicate IssuePolicy.new(users(:admin), issue), :export?
  end
end
