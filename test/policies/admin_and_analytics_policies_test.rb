require "test_helper"

class AdminAndAnalyticsPoliciesTest < ActiveSupport::TestCase
  test "analytics policy restricts access to staff" do
    assert_not AnalyticsPolicy.new(users(:member), :analytics).index?
    assert_predicate AnalyticsPolicy.new(users(:maintenance), :analytics), :index?
    assert_predicate AnalyticsPolicy.new(users(:dispatcher), :analytics), :export?
    assert_predicate AnalyticsPolicy.new(users(:admin), :analytics), :index?
  end

  test "building policy restricts management to admin" do
    building = buildings(:building_a)

    assert_not BuildingPolicy.new(users(:dispatcher), building).create?
    assert_predicate BuildingPolicy.new(users(:admin), building), :create?
    assert_predicate BuildingPolicy.new(users(:admin), building), :destroy?
  end

  test "user policy restricts user role management to admin" do
    target = users(:member)

    assert_not UserPolicy.new(users(:dispatcher), target).update?
    assert_predicate UserPolicy.new(users(:admin), target), :update?
  end

  test "upvote policy requires authenticated user and visible issue" do
    public_upvote = IssueUpvote.new(issue: issues(:broken_projector), user: users(:member))
    internal_upvote = IssueUpvote.new(issue: issues(:internal_security_alert), user: users(:member))

    assert_not IssueUpvotePolicy.new(nil, public_upvote).create?
    assert_predicate IssueUpvotePolicy.new(users(:member), public_upvote), :create?
    assert_not IssueUpvotePolicy.new(users(:member), internal_upvote).create?
  end
end
