class SessionsController < ApplicationController
  skip_before_action :authenticate_user!
  skip_before_action :set_current_office
  rate_limit to: 10, within: 3.minutes, only: :create,
    by: -> { request.remote_ip },
    with: -> { head :too_many_requests }

  def new
  end

  def create
    user = User.find_by("LOWER(email) = ?", params[:email].to_s.strip.downcase)

    unless user&.authenticate(params[:password])
      return redirect_to new_session_path, alert: "Email or password is incorrect."
    end

    memberships = user.office_memberships
    if memberships.empty?
      return redirect_to new_session_path, alert: "Your account has no office access."
    end

    reset_session
    session[:user_id] = user.id
    session[:password_digest] = user.password_digest

    if memberships.one?
      session[:office_id] = memberships.first.office_id
      redirect_to root_path
    else
      redirect_to new_office_selection_path
    end
  end

  def destroy
    reset_session
    redirect_to new_session_path, notice: "You have signed out."
  end
end
