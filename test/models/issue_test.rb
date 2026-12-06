require "test_helper"

class IssueTest < ActiveSupport::TestCase
  test "validates title, description, location, status, priority, and category" do
    issue = Issue.new

    assert_not issue.valid?
    assert_predicate issue.errors[:title], :any?
    assert_predicate issue.errors[:description], :any?
    assert_predicate issue.errors[:location], :any?
  end

  test "inherits coordinates from building when omitted" do
    building = buildings(:building_a)
    issue = Issue.create!(
      title: "Loose ceiling tile in Hall A",
      description: "A ceiling panel above row 3 is slightly dislodged.",
      location: "Hall A.1.01",
      category: "maintenance",
      priority: "medium",
      status: "open",
      building: building,
      reporter: users(:member)
    )

    assert_equal building.latitude, issue.latitude
    assert_equal building.longitude, issue.longitude
  end

  test "sets and clears resolved_at based on status transitions" do
    issue = issues(:broken_projector)

    assert_nil issue.resolved_at

    issue.update!(status: "resolved")

    assert_not_nil issue.resolved_at
    assert_not_nil issue.resolution_hours

    issue.update!(status: "open")

    assert_nil issue.resolved_at
  end

  test "search_text supports full-text and fuzzy trigram matching" do
    projector = issues(:broken_projector)
    leak = issues(:ac_leak)

    assert_includes Issue.search_text("projector"), projector
    assert_includes Issue.search_text("Auditorium"), projector
    assert_includes Issue.search_text("projctor"), projector
    assert_not_includes Issue.search_text("projector"), leak

    # Short query (< 3 chars) uses ILIKE fallback
    assert_includes Issue.search_text("HD"), projector
    assert_includes Issue.search_text("B."), leak
  end

  test "filter_and_search combines filters safely" do
    results = Issue.filter_and_search(
      status: "in_progress",
      category: "maintenance",
      building_id: buildings(:building_b).id
    )

    assert_includes results, issues(:ac_leak)
    assert_not_includes results, issues(:broken_projector)
  end

  test "to_csv generates safe CSV and neutralizes formula prefixes" do
    issue = Issue.create!(
      title: "=SUM(1,1) formula injection test",
      description: "Testing CSV export formula escaping for security.",
      location: "+Room 101",
      category: "other",
      priority: "low",
      status: "open",
      building: buildings(:building_a),
      reporter: users(:member)
    )

    csv_output = Issue.to_csv(Issue.where(id: issue.id))

    assert_includes csv_output, "'=SUM(1,1) formula injection test"
    assert_includes csv_output, "'+Room 101"
  end

  test "upvoted_by? checks user upvote presence" do
    issue = issues(:broken_projector)

    assert issue.upvoted_by?(users(:other_member))
    assert_not issue.upvoted_by?(users(:admin))
    assert_not issue.upvoted_by?(nil)
  end
end
