require "test_helper"

module Users
  class OmniauthCallbacksControllerTest < ActionDispatch::IntegrationTest
    setup do
      OmniAuth.config.test_mode = true
    end

    teardown do
      OmniAuth.config.mock_auth[:entra_id] = nil
      OmniAuth.config.test_mode = false
    end

    test "allows sign in with @ipt.pt email" do
      OmniAuth.config.mock_auth[:entra_id] = OmniAuth::AuthHash.new(
        provider: "entra_id",
        uid: "entra-ipt-001",
        info: { email: "joao.silva@ipt.pt", name: "Joao Silva" }
      )

      assert_difference("User.count", 1) do
        post user_entra_id_omniauth_callback_url
      end

      assert_redirected_to root_url
    end

    test "rejects sign in from non-ipt email domain" do
      OmniAuth.config.mock_auth[:entra_id] = OmniAuth::AuthHash.new(
        provider: "entra_id",
        uid: "entra-ext-002",
        info: { email: "outsider@gmail.com", name: "Outsider" }
      )

      assert_no_difference("User.count") do
        post user_entra_id_omniauth_callback_url
      end

      assert_redirected_to new_user_session_url
    end
  end
end
