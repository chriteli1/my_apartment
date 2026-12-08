class Apartment < ApplicationRecord
  belongs_to :building, inverse_of: :apartments
  belongs_to :resident, class_name: "User", inverse_of: :resident_apartments

  validates :unit_number, presence: true, uniqueness: { scope: :building_id }
end
