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
end
