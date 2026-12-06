require "test_helper"

class BuildingTest < ActiveSupport::TestCase
  test "validates required fields and normalizes code" do
    building = Building.new(
      name: "New Annex",
      code: " ann ",
      latitude: 39.6002,
      longitude: -8.3891
    )

    assert_predicate building, :valid?
    assert_equal "ANN", building.code
    assert_equal "ANN - New Annex", building.display_name
  end

  test "rejects out-of-range coordinates" do
    building = Building.new(
      name: "Invalid",
      code: "INV",
      latitude: 120.0,
      longitude: -200.0
    )

    assert_not building.valid?
    assert_predicate building.errors[:latitude], :any?
    assert_predicate building.errors[:longitude], :any?
  end

  test "counts active issues" do
    assert_equal 1, buildings(:building_a).open_issues_count
    assert_equal 2, buildings(:building_b).open_issues_count
  end
end
