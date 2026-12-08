require "rails_helper"

RSpec.describe "Apartments", type: :request do
  def create_staff
    user = User.create!(username: "manager", email: "manager@example.test", password: "password")
    office = Office.create!(name: "North Management")
    OfficeMembership.create!(user: user, office: office, role: :manager)
    [ user, office ]
  end

  def sign_in(user)
    post session_path, params: { email: user.email, password: "password" }
  end

  def invitation_token
    message = ActionMailer::Base.deliveries.last
    body = message.parts.find { |part| part.mime_type == "text/plain" }.body.decoded
    url = URI.extract(body, [ "http", "https" ]).first
    URI.decode_www_form(URI.parse(url).query).to_h.fetch("token")
  end

  it "invites a resident, sets their password, and limits them to assigned apartments" do
    staff, office = create_staff
    building = office.buildings.create!(name: "Oak House")
    other_office = Office.create!(name: "South Management")
    other_building = other_office.buildings.create!(name: "Pine House")
    other_resident = User.create!(
      username: "other",
      email: "other@example.test",
      password: "password"
    )
    other_apartment = other_building.apartments.create!(unit_number: "2B", resident: other_resident)
    sign_in(staff)

    expect {
      post building_apartments_path(building), params: {
        apartment: {
          unit_number: "1A",
          floor: 1,
          resident_email: "resident@example.test"
        }
      }
    }.to change(User, :count).by(1).and change(Apartment, :count).by(1)

    resident = User.find_by!(email: "resident@example.test")
    apartment = building.apartments.find_by!(unit_number: "1A")
    expect(apartment.resident).to eq(resident)
    expect(response).to redirect_to(building_path(building))
    expect(ActionMailer::Base.deliveries.last.to).to eq([ resident.email ])

    patch password_reset_path, params: {
      token: invitation_token,
      password: "resident-password",
      password_confirmation: "resident-password"
    }
    expect(response).to redirect_to(new_session_path)

    post session_path, params: {
      email: resident.email,
      password: "resident-password"
    }
    expect(response).to redirect_to(resident_apartments_path)

    get resident_apartment_path(apartment)
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Oak House", "1A")

    get resident_apartment_path(other_apartment)
    expect(response).to have_http_status(:not_found)
  end

  it "does not let office staff manage another office's apartments" do
    staff, = create_staff
    other_building = Office.create!(name: "South Management")
      .buildings.create!(name: "Pine House")
    sign_in(staff)

    get new_building_apartment_path(other_building)

    expect(response).to have_http_status(:not_found)
  end
end
