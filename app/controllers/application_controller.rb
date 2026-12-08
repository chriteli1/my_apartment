class ApplicationController < ActionController::Base
  before_action :authenticate_user!
  before_action :set_current_office

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  private

  def authenticate_user!
    user = User.find_by(id: session[:user_id])
    session_digest = session[:password_digest].to_s
    if user && session_digest.present? && user.password_digest.present? &&
        ActiveSupport::SecurityUtils.secure_compare(session_digest, user.password_digest)
      Current.user = user
      return
    end

    reset_session
    redirect_to new_session_path, alert: "Please sign in to continue."
  end

  def set_current_office
    memberships = Current.user.office_memberships.includes(:office)
    if memberships.none?
      return if Current.user.resident_apartments.exists?

      reset_session
      redirect_to new_session_path, alert: "Your account has no office or apartment access."
      return
    end

    membership = memberships.find_by(office_id: session[:office_id])

    if membership.nil? && memberships.one?
      membership = memberships.first
      session[:office_id] = membership.office_id
    end

    if membership
      Current.office_membership = membership
      Current.office = membership.office
    elsif memberships.many?
      redirect_to new_office_selection_path
    else
      reset_session
      redirect_to new_session_path, alert: "Your account has no office or apartment access."
    end
  end
end
