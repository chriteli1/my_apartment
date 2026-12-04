require "rails_helper"

RSpec.describe OfficeMembership, type: :model do
  it "accepts staff roles" do
    membership = described_class.new(
      office: Office.create!(name: "North Management"),
      user: User.create!(username: "staff", email: "staff@example.com", password: "password"),
      role: :accountant
    )

    expect(membership).to be_valid
  end

  it "rejects resident access as an office staff role" do
    membership = described_class.new(
      office: Office.create!(name: "North Management"),
      user: User.create!(username: "resident", email: "resident@example.com", password: "password"),
      role: "resident"
    )

    expect(membership).not_to be_valid
  end

  it "prevents a user from joining the same office more than once" do
    office = Office.create!(name: "North Management")
    user = User.create!(username: "staff", email: "staff@example.com", password: "password")
    described_class.create!(office: office, user: user, role: :manager)

    membership = described_class.new(
      office: office,
      user: user,
      role: :manager
    )

    expect(membership).not_to be_valid
  end

  it "allows a user to join multiple offices" do
    user = User.create!(username: "staff", email: "staff@example.com", password: "password")
    membership = described_class.create!(
      office: Office.create!(name: "South Management"),
      user: user,
      role: :manager
    )

    expect(user.offices).to include(membership.office)
  end
end
