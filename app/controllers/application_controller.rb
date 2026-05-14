class ApplicationController < ActionController::Base
  before_action :authenticate_user!, unless: :public_page?
  before_action :configure_permitted_parameters, if: :devise_controller?

  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:name, :phone])
    devise_parameter_sanitizer.permit(:account_update, keys: [:name, :phone])
  end

  def public_page?
    controller_name == "home" || devise_controller?
  end

  def require_admin!
    redirect_to dashboard_path, alert: "Akses ditolak." unless current_user&.admin?
  end
end
