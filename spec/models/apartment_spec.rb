require "rails_helper"

RSpec.describe Apartment, type: :model do
  it "requires a unit number unique within its building" do
    office = Office.create!(name: "North Management")
    building = office.buildings.create!(name: "Oak House")
    resident = User.create!(username: "alex", email: "alex@example.test", password: "password")
    building.apartments.create!(unit_number: "1A", resident: resident)

    duplicate = building.apartments.build(unit_number: "1A", resident: resident)

    expect(duplicate).not_to be_valid
    expect(duplicate.errors[:unit_number]).to include("has already been taken")
  end

  it "requires a resident account" do
    office = Office.create!(name: "North Management")
    building = office.buildings.create!(name: "Oak House")
    apartment = building.apartments.build(unit_number: "1A")

    expect(apartment).not_to be_valid
    expect(apartment.errors[:resident]).to include("must exist")
  end

  it "assigns a resident user as responsible for the apartment's full charges" do
    office = Office.create!(name: "North Management")
    building = office.buildings.create!(name: "Oak House")
    resident = User.create!(username: "alex", email: "alex@example.test", password: "password")
    apartment = building.apartments.create!(unit_number: "1A", resident: resident)

    expect(apartment.resident).to eq(resident)
    expect(resident.resident_apartments).to include(apartment)
  end

  it "allows a resident account without an office staff membership" do
    office = Office.create!(name: "North Management")
    building = office.buildings.create!(name: "Oak House")
    resident = User.create!(username: "sam", email: "sam@example.test", password: "password")

    expect(building.apartments.create!(unit_number: "1A", resident: resident)).to be_persisted
    expect(resident.office_memberships).to be_empty
  end
end
