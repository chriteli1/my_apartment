class Building < ApplicationRecord
  belongs_to :office, inverse_of: :buildings

  validates :name, presence: true
end
