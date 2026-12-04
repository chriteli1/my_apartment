class PasswordResetsController < ApplicationController
  skip_before_action :authenticate_user!
  skip_before_action :set_current_office
  rate_limit to: 5, within: 15.minutes, only: :create,
    by: -> { request.remote_ip },
    with: -> { head :too_many_requests }

  def new
  end

  def create
    email = params[:email].to_s.strip.downcase
    user = User.find_by("LOWER(email) = ?", email) if email.present?
    PasswordResetsMailer.reset_instructions(user).deliver_now if user

    redirect_to new_session_path,
      notice: "If an account exists for that email, password reset instructions have been sent."
  end

  def edit
    @user = user_from_token
    return if @user

    redirect_to new_password_reset_path, alert: "That reset link is invalid or expired."
  end

  def update
    @user = user_from_token
    unless @user
      return redirect_to new_password_reset_path, alert: "That reset link is invalid or expired."
    end

    password = params[:password].to_s
    if password.length < 12
      @user.errors.add(:password, "must be at least 12 characters")
      return render :edit, status: :unprocessable_entity
    end

    if @user.update(password: password, password_confirmation: params[:password_confirmation])
      redirect_to new_session_path, notice: "Your password has been reset. Please sign in."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def user_from_token
    token = params[:token]
    return unless token.is_a?(String) && token.present?

    User.find_by_token_for(:password_reset, token)
  end
end
