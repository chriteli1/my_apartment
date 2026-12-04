require "rails_helper"

RSpec.describe "Buildings", type: :request do
  def create_staff(email:, role:, office_name:)
    user = User.create!(username: email, email: email, password: "password")
    office = Office.create!(name: office_name)
    OfficeMembership.create!(user: user, office: office, role: role)
    [ user, office ]
  end

  def sign_in(user)
    post session_path, params: { email: user.email, password: "password" }
  end

  it "creates buildings within the active office" do
    user, office = create_staff(
      email: "manager@example.test",
      role: :manager,
      office_name: "North Management"
    )
    sign_in(user)

    expect {
      post buildings_path, params: {
        building: {
          name: "Oak House",
          address: "1 Main Street",
          postal_code: "1000",
          city: "Thessaloniki"
        }
      }
    }.to change(office.buildings, :count).by(1)

    expect(response).to redirect_to(building_path(office.buildings.last))
  end

  it "does not expose buildings belonging to another office" do
    user, office = create_staff(
      email: "manager@example.test",
      role: :manager,
      office_name: "North Management"
    )
    other_office = Office.create!(name: "South Management")
    other_building = other_office.buildings.create!(name: "Hidden House")
    sign_in(user)

    get buildings_path

    expect(response).to have_http_status(:ok)
    expect(response.body).not_to include("Hidden House")

    get building_path(other_building)

    expect(response).to have_http_status(:not_found)
    expect(office.buildings).to be_empty

    patch building_path(other_building), params: {
      building: { name: "Changed from another office" }
    }

    expect(response).to have_http_status(:not_found)
    expect(other_building.reload.name).to eq("Hidden House")
  end

  it "ignores a submitted office id and creates in the active office" do
    user, office = create_staff(
      email: "manager@example.test",
      role: :manager,
      office_name: "North Management"
    )
    other_office = Office.create!(name: "South Management")
    sign_in(user)

    post buildings_path, params: {
      building: { name: "Oak House", office_id: other_office.id }
    }

    expect(response).to redirect_to(building_path(office.buildings.last))
    expect(office.buildings.last.office_id).to eq(office.id)
    expect(other_office.buildings).to be_empty
  end

  it "allows accountants to view buildings but forbids building changes" do
    user, office = create_staff(
      email: "accountant@example.test",
      role: :accountant,
      office_name: "North Management"
    )
    sign_in(user)

    get buildings_path
    expect(response).to have_http_status(:ok)

    post buildings_path, params: { building: { name: "Oak House" } }

    expect(response).to have_http_status(:forbidden)
    expect(office.buildings).to be_empty
  end
end
