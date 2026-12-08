class ResidentInvitationsMailer < ApplicationMailer
  def invitation(user)
    @user = user
    @token = user.generate_token_for(:password_reset)

    mail(to: user.email, subject: "You're invited to the apartment portal")
  end
end
