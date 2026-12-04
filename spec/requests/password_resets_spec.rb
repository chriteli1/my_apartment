require "rails_helper"

RSpec.describe "Password resets", type: :request do
  def create_user
    User.create!(
      username: "staff",
      email: "staff@example.test",
      password: "current-password"
    )
  end

  def token_from_last_email
    message = ActionMailer::Base.deliveries.last
    body = message.parts.find { |part| part.mime_type == "text/plain" }.body.decoded
    url = URI.extract(body, [ "http", "https" ]).first
    URI.decode_www_form(URI.parse(url).query).to_h.fetch("token")
  end

  describe "POST /password_reset" do
    it "sends reset instructions and uses the same response for unknown addresses" do
      user = create_user

      expect {
        post password_reset_path, params: { email: user.email }
      }.to change(ActionMailer::Base.deliveries, :count).by(1)

      expect(response).to redirect_to(new_session_path)
      expect(flash[:notice]).to include("If an account exists")
      expect(ActionMailer::Base.deliveries.last.to).to eq([ user.email ])

      expect {
        post password_reset_path, params: { email: "unknown@example.test" }
      }.not_to change(ActionMailer::Base.deliveries, :count)
      expect(response).to redirect_to(new_session_path)
      expect(flash[:notice]).to include("If an account exists")
    end
  end

  describe "PATCH /password_reset" do
    it "changes the password and invalidates existing sessions" do
      user = create_user
      office = Office.create!(name: "North Management")
      OfficeMembership.create!(user: user, office: office, role: :manager)
      post session_path, params: { email: user.email, password: "current-password" }
      post password_reset_path, params: { email: user.email }
      token = token_from_last_email

      patch password_reset_path, params: {
        token: token,
        password: "replacement-password",
        password_confirmation: "replacement-password"
      }

      expect(response).to redirect_to(new_session_path)
      expect(user.reload.authenticate("replacement-password")).to eq(user)

      get root_path
      expect(response).to redirect_to(new_session_path)
    end

    it "rejects a short password without consuming the reset token" do
      user = create_user
      post password_reset_path, params: { email: user.email }
      token = token_from_last_email

      patch password_reset_path, params: {
        token: token,
        password: "short",
        password_confirmation: "short"
      }

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("at least 12 characters")

      patch password_reset_path, params: {
        token: token,
        password: "replacement-password",
        password_confirmation: "replacement-password"
      }

      expect(response).to redirect_to(new_session_path)
      expect(user.reload.authenticate("replacement-password")).to eq(user)
    end

    it "rejects expired or invalid reset tokens" do
      patch password_reset_path, params: {
        token: "invalid-token",
        password: "replacement-password",
        password_confirmation: "replacement-password"
      }

      expect(response).to redirect_to(new_password_reset_path)
      expect(flash[:alert]).to include("invalid or expired")
    end

    it "rejects expired tokens" do
      user = create_user
      post password_reset_path, params: { email: user.email }
      token = token_from_last_email

      travel_to(16.minutes.from_now) do
        patch password_reset_path, params: {
          token: token,
          password: "replacement-password",
          password_confirmation: "replacement-password"
        }
      end

      expect(response).to redirect_to(new_password_reset_path)
      expect(user.reload.authenticate("current-password")).to eq(user)
    end
  end
end
