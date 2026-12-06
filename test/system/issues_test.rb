require "application_system_test_case"

class IssuesTest < ApplicationSystemTestCase
  test "visiting dashboard and filtering issues" do
    visit root_url

    assert_selector "h1", text: "Campus Maintenance"

    visit issues_url

    assert_selector "h1", text: "Campus Issues"
    assert_text issues(:broken_projector).title

    fill_in "Search", with: "projector"
    click_on "Apply Filters"

    assert_text issues(:broken_projector).title
    assert_no_text issues(:ac_leak).title
  end

  test "creating an issue and showing validation errors" do
    sign_in users(:member)
    visit new_issue_url

    click_on "Submit Issue Report"

    assert_selector ".is-invalid"

    fill_in "Issue Title", with: "Door hinge broken in Lab B"
    select "B - Building B - Labs", from: "Building"
    fill_in "Specific Room / Area", with: "Lab B.2.01"
    fill_in "Description", with: "The main lab entrance hinge is bent and prevents the door from latching."
    click_on "Submit Issue Report"

    assert_text "Campus issue reported successfully."
    assert_text "Door hinge broken in Lab B"
  end
end
