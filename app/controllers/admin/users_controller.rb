class Admin::UsersController < ApplicationController
  before_action :require_admin!
  before_action :set_user, only: [:show, :edit, :update, :destroy, :toggle_role]

  def index
    @users = User.order(created_at: :desc).page(params[:page]).per(20)
    @users = @users.where("name LIKE ? OR email LIKE ?", "%#{params[:q]}%", "%#{params[:q]}%") if params[:q].present?
  end

  def show
    @campaigns = @user.campaigns.order(created_at: :desc)
  end

  def toggle_role
    new_role = @user.admin? ? :user : :admin
    @user.update!(role: new_role)
    redirect_to admin_users_path, notice: "Role #{@user.name} diubah ke #{new_role}."
  end

  def destroy
    @user.destroy
    redirect_to admin_users_path, notice: "User dihapus."
  end

  private

  def set_user
    @user = User.find(params[:id])
  end
end
