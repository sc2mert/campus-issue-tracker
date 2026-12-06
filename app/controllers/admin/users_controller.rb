module Admin
  class UsersController < ApplicationController
    before_action :authenticate_user!

    def index
      authorize User
      @users = policy_scope(User).order(:role, :name)
    end

    def update
      @user = User.find(params[:id])
      authorize @user

      user_params = params.require(:user).permit(:role)
      if @user == current_user && user_params[:role] != "admin" && User.admin.count <= 1
        redirect_to admin_users_path, alert: "Cannot remove admin role from the last administrator."
        return
      end

      if @user.update(user_params)
        redirect_to admin_users_path, notice: "Updated role for #{@user.name} to #{@user.display_role}."
      else
        redirect_to admin_users_path, alert: @user.errors.full_messages.to_sentence
      end
    end
  end
end
