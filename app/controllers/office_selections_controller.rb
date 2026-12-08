class OfficeSelectionsController < ApplicationController
  skip_before_action :set_current_office

  def new
    @office_memberships = Current.user.office_memberships.includes(:office)
    return unless @office_memberships.empty? && Current.user.resident_apartments.exists?

    redirect_to resident_apartments_path
  end

  def create
    membership = Current.user.office_memberships.find_by(id: params[:office_membership_id])

    if membership
      session[:office_id] = membership.office_id
      redirect_to root_path, notice: "Office selected."
    else
      redirect_to new_office_selection_path, alert: "Select an office you belong to."
    end
  end
end
