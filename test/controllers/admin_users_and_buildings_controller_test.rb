require "test_helper"

class AdminUsersAndBuildingsControllerTest < ActionDispatch::IntegrationTest
  test "non-admin cannot access admin endpoints" do
    sign_in users(:dispatcher)

    get admin_users_url

    assert_redirected_to root_url

    get admin_buildings_url

    assert_redirected_to root_url
  end

  test "admin can list users and update user role" do
    sign_in users(:admin)

    get admin_users_url

    assert_response :success

    target = users(:member)
    patch admin_user_url(target), params: { user: { role: "maintenance" } }

    assert_redirected_to admin_users_url
    assert_equal "maintenance", target.reload.role
  end

  test "admin cannot demote the last remaining admin" do
    sign_in users(:admin)

    patch admin_user_url(users(:admin)), params: { user: { role: "member" } }

    assert_redirected_to admin_users_url
    assert_equal "admin", users(:admin).reload.role
  end

  test "admin can create and update buildings" do
    sign_in users(:admin)

    get admin_buildings_url

    assert_response :success

    assert_difference("Building.count", 1) do
      post admin_buildings_url, params: {
        building: {
          code: "C",
          name: "Building C - Workshops",
          latitude: 39.6003,
          longitude: -8.3891
        }
      }
    end
    assert_redirected_to admin_buildings_url

    building = Building.find_by!(code: "C")
    patch admin_building_url(building), params: { building: { name: "Building C - Updated" } }

    assert_redirected_to admin_buildings_url
    assert_equal "Building C - Updated", building.reload.name

    assert_difference("Building.count", -1) do
      delete admin_building_url(building)
    end
  end
end
