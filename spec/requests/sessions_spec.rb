require "rails_helper"

RSpec.describe "Sessions", type: :request do
  def create_user(email: "staff@example.com", password: "password")
    User.create!(username: "staff", email: email, password: password)
  end

  def add_office_membership(user, office_name)
    office = Office.create!(name: office_name)
    OfficeMembership.create!(user: user, office: office, role: :manager)
  end

  describe "POST /session" do
    it "signs in a staff user and sets their sole office as current" do
      user = create_user
      add_office_membership(user, "North Management")

      post session_path, params: { email: user.email, password: "password" }

      expect(response).to redirect_to(root_path)
      follow_redirect!
      expect(response.body).to include("North Management")
    end

    it "requires a user with multiple offices to select one" do
      user = create_user
      add_office_membership(user, "North Management")
      add_office_membership(user, "South Management")

      post session_path, params: { email: user.email, password: "password" }

      expect(response).to redirect_to(new_office_selection_path)
      follow_redirect!
      expect(response.body).to include("North Management", "South Management")
    end

    it "rejects an incorrect password" do
      user = create_user
      add_office_membership(user, "North Management")

      post session_path, params: { email: user.email, password: "wrong" }

      expect(response).to redirect_to(new_session_path)
      follow_redirect!
      expect(response.body).to include("Email or password is incorrect.")
    end

    it "rejects a user without office or apartment access" do
      user = create_user

      post session_path, params: { email: user.email, password: "password" }

      expect(response).to redirect_to(new_session_path)
      follow_redirect!
      expect(response.body).to include("Your account has no office or apartment access.")
    end

    it "signs in a resident without an office membership" do
      resident = create_user(email: "resident@example.com")
      building = Office.create!(name: "North Management").buildings.create!(name: "Oak House")
      apartment = building.apartments.create!(unit_number: "1A", resident: resident)

      post session_path, params: { email: resident.email, password: "password" }

      expect(response).to redirect_to(resident_apartments_path)
      follow_redirect!
      expect(response.body).to include("Oak House", "1A")

      get resident_apartment_path(apartment)
      expect(response).to have_http_status(:ok)
    end
  end

  describe "POST /office_selection" do
    it "only selects an office that the signed-in user belongs to" do
      user = create_user
      membership = add_office_membership(user, "North Management")
      other_user = create_user(email: "other@example.com")
      other_membership = add_office_membership(other_user, "South Management")

      post session_path, params: { email: user.email, password: "password" }
      post office_selection_path, params: { office_membership_id: other_membership.id }

      expect(response).to redirect_to(new_office_selection_path)
      follow_redirect!
      expect(response.body).to include("Select an office you belong to.")

      post office_selection_path, params: { office_membership_id: membership.id }
      follow_redirect!
      expect(response.body).to include("North Management")
      expect(response.body).not_to include("South Management")
    end
  end

  describe "DELETE /session" do
    it "signs out the user" do
      user = create_user
      add_office_membership(user, "North Management")
      post session_path, params: { email: user.email, password: "password" }

      delete session_path

      expect(response).to redirect_to(new_session_path)
      follow_redirect!
      expect(response.body).to include("Sign in")
    end
  end
end
