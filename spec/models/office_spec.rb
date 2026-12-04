require "rails_helper"

RSpec.describe Office, type: :model do
  it "has staff users through office memberships" do
    office = Office.create!(name: "North Management")
    user = User.create!(username: "manager", email: "manager@example.com", password: "password")
    OfficeMembership.create!(office: office, user: user, role: :manager)

    expect(office.users).to contain_exactly(user)
  end

  it "requires a name" do
    expect(described_class.new).not_to be_valid
  end
end
