class ApartmentsController < ApplicationController
  before_action :authorize_apartment_management!
  before_action :set_building
  before_action :set_apartment, only: %i[edit update]

  def new
    @apartment = @building.apartments.build
  end

  def create
    @apartment = @building.apartments.build(apartment_params)
    @resident_email = params.dig(:apartment, :resident_email).to_s.strip.downcase

    return render :new, status: :unprocessable_entity unless assign_resident

    save_apartment
  end

  def edit
    @resident_email = @apartment.resident.email
  end

  def update
    @resident_email = params.dig(:apartment, :resident_email).to_s.strip.downcase
    @apartment.assign_attributes(apartment_params)

    return render :edit, status: :unprocessable_entity unless assign_resident

    save_apartment
  end

  private

  def authorize_apartment_management!
    return if OfficePolicy.new(Current.office_membership).manage_buildings?

    head :forbidden
  end

  def set_building
    @building = Current.office.buildings.find(params[:building_id])
  end

  def set_apartment
    @apartment = @building.apartments.find(params[:id])
  end

  def apartment_params
    params.require(:apartment).permit(:unit_number, :floor, :description)
  end

  def assign_resident
    if @resident_email.blank?
      @apartment.errors.add(:resident_email, "can't be blank")
      return false
    end

    @resident = User.find_by("LOWER(email) = ?", @resident_email)
    unless @resident
      @resident = User.new(
        email: @resident_email,
        password: SecureRandom.urlsafe_base64(32)
      )
      unless @resident.valid?
        @resident.errors.each do |error|
          @apartment.errors.add(:resident_email, error.message)
        end
        return false
      end
      @new_resident = true
    end

    @apartment.resident = @resident
  end

  def save_apartment
    Apartment.transaction do
      @resident.save! if @new_resident
      @apartment.save!
    end

    ResidentInvitationsMailer.invitation(@resident).deliver_now if @new_resident
    redirect_to building_path(@building), notice: apartment_notice
  rescue ActiveRecord::RecordInvalid => error
    @apartment.errors.merge!(error.record.errors) unless error.record == @apartment
    render(@apartment.persisted? ? :edit : :new, status: :unprocessable_entity)
  end

  def apartment_notice
    return "Apartment saved and resident invitation sent." if @new_resident

    "Apartment saved."
  end
end
