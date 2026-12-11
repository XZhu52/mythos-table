class ApplicationController < ActionController::Base
  before_action :authenticate_user!
  before_action :configure_permitted_parameters, if: :devise_controller?

  rescue_from ActionPolicy::Unauthorized, with: :user_not_authorized

  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [ :display_name ])
    devise_parameter_sanitizer.permit(:account_update, keys: [ :display_name ])
  end

  private

  def user_not_authorized
    respond_to do |format|
      format.html { redirect_back_or_to root_path, alert: "You're not authorized for that." }
      format.json { render json: { ok: false, error: "You're not authorized for that." }, status: :forbidden }
    end
  end
end
