class DashboardController < ApplicationController
  def show
    return redirect_to resident_apartments_path unless Current.office_membership

    @can_manage_buildings = OfficePolicy.new(Current.office_membership).manage_buildings?
    @has_resident_apartments = Current.user.resident_apartments.exists?
  end
end
