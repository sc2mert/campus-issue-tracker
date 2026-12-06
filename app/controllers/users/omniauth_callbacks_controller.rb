module Users
  class OmniauthCallbacksController < Devise::OmniauthCallbacksController
    skip_before_action :verify_authenticity_token, only: :entra_id

    def entra_id
      auth = request.env["omniauth.auth"]

      unless ipt_email?(auth)
        redirect_to new_user_session_path, alert: "Only @ipt.pt institutional accounts are allowed."
        return
      end

      @user = User.from_omniauth(auth)

      if @user.persisted?
        sign_in_and_redirect @user, event: :authentication
        set_flash_message(:notice, :success, kind: "Microsoft") if is_navigational_format?
      else
        session["devise.entra_id_data"] = auth.except(:extra)
        redirect_to new_user_registration_url, alert: @user.errors.full_messages.join("\n")
      end
    end

    def failure
      redirect_to root_path, alert: "Authentication failed: #{failure_message}"
    end

    private

    def ipt_email?(auth)
      email = auth&.info&.email
      email.present? && email.downcase.end_with?("@ipt.pt")
    end
  end
end
