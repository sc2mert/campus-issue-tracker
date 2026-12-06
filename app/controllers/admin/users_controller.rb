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

      new_role = params.require(:user)[:role].to_s
      unless User.roles.key?(new_role)
        redirect_to admin_users_path, alert: "Invalid role selected."
        return
      end

      if @user == current_user && new_role != "admin" && User.admin.count <= 1
        redirect_to admin_users_path, alert: "Cannot remove admin role from the last administrator."
        return
      end

      @user.role = new_role
      if @user.save
        redirect_to admin_users_path, notice: "Updated role for #{@user.name} to #{@user.display_role}."
      else
        redirect_to admin_users_path, alert: @user.errors.full_messages.to_sentence
      end
    end
  end
end
