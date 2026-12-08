require "rails_helper"

RSpec.describe User, type: :model do
  describe "#authenticate" do
    let(:user) do
      User.create!(
        username: "test-user",
        email: "test@example.com",
        password: "password"
      )
    end

    it "returns the user when the password is correct" do
      expect(user.authenticate("password")).to eq(user)
    end

    it "returns false when the password is incorrect" do
      expect(user.authenticate("incorrect")).to be(false)
    end
  end

  it "invalidates password-reset tokens when the password changes" do
    user = User.create!(
      username: "test-user",
      email: "test@example.com",
      password: "password"
    )
    token = user.generate_token_for(:password_reset)

    user.update!(password: "a-new-long-password")

    expect(User.find_by_token_for(:password_reset, token)).to be_nil
  end

  it "does not embed the password digest in a reset token" do
    user = User.create!(
      username: "test-user",
      email: "test@example.com",
      password: "password"
    )

    expect(user.generate_token_for(:password_reset)).not_to include(user.password_digest)
  end

  it "normalizes and requires a unique email address" do
    User.create!(
      username: "first-user",
      email: "  STAFF@example.test ",
      password: "password"
    )
    duplicate = User.new(
      username: "second-user",
      email: "staff@EXAMPLE.test",
      password: "password"
    )

    expect(duplicate).not_to be_valid
    expect(duplicate.errors[:email]).to include("has already been taken")
  end

  it "rejects an invalid email address" do
    user = User.new(email: "not-an-email", password: "password")

    expect(user).not_to be_valid
    expect(user.errors[:email]).to include("is invalid")
  end
end
