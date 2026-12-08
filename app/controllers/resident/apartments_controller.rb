module Resident
  class ApartmentsController < ApplicationController
    def index
      @apartments = Current.user.resident_apartments.includes(building: :office).order(:unit_number)
    end

    def show
      @apartment = Current.user.resident_apartments.includes(building: :office).find(params[:id])
    end
  end
end
