class PasswordResetsMailer < ApplicationMailer
  def reset_instructions(user)
    @user = user
    @token = user.generate_token_for(:password_reset)

    mail(to: user.email, subject: "Reset your password")
  end
end
