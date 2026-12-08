class BuildingsController < ApplicationController
  before_action :authorize_building_view!
  before_action :authorize_building_management!, only: %i[new create edit update]
  before_action :set_building, only: %i[show edit update]

  def index
    @buildings = Current.office.buildings.order(:name)
  end

  def show
    @apartments = @building.apartments.includes(:resident).order(:unit_number)
  end

  def new
    @building = Current.office.buildings.build
  end

  def create
    @building = Current.office.buildings.build(building_params)

    if @building.save
      redirect_to building_path(@building), notice: "Building created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @building.update(building_params)
      redirect_to building_path(@building), notice: "Building updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def authorize_building_view!
    return if OfficePolicy.new(Current.office_membership).view_buildings?

    head :forbidden
  end

  def authorize_building_management!
    return if OfficePolicy.new(Current.office_membership).manage_buildings?

    head :forbidden
  end

  def set_building
    @building = Current.office.buildings.find(params[:id])
  end

  def building_params
    params.require(:building).permit(:name, :address, :postal_code, :city)
  end
end
