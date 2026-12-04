require "rails_helper"

RSpec.describe Building, type: :model do
  it "requires a name and an office" do
    building = described_class.new(name: "")

    expect(building).not_to be_valid
    expect(building.errors.attribute_names).to include(:name, :office)
  end
end
