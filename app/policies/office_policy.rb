class OfficePolicy
  def initialize(membership)
    @membership = membership
  end

  def view_buildings?
    @membership&.role.in?(%w[office_admin manager accountant])
  end

  def manage_buildings?
    @membership&.role.in?(%w[office_admin manager])
  end
end
