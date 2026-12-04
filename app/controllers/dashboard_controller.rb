class DashboardController < ApplicationController
  def show
    @can_manage_buildings = OfficePolicy.new(Current.office_membership).manage_buildings?
  end
end
