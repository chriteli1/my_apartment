require "rails_helper"

RSpec.describe OfficePolicy do
  describe "#view_buildings?" do
    it "allows every office staff role to view buildings" do
      %w[office_admin manager accountant].each do |role|
        membership = OfficeMembership.new(role: role)

        expect(described_class.new(membership).view_buildings?).to be(true)
      end
    end

    it "denies access without an office membership" do
      expect(described_class.new(nil).view_buildings?).to be(false)
    end
  end

  describe "#manage_buildings?" do
    it "allows administrators and managers" do
      %w[office_admin manager].each do |role|
        membership = OfficeMembership.new(role: role)

        expect(described_class.new(membership).manage_buildings?).to be(true)
      end
    end

    it "denies management to accountants" do
      membership = OfficeMembership.new(role: :accountant)

      expect(described_class.new(membership).manage_buildings?).to be(false)
    end
  end
end
