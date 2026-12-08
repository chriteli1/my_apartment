class Building < ApplicationRecord
  belongs_to :office, inverse_of: :buildings

  has_many :apartments, dependent: :destroy, inverse_of: :building

  validates :name, presence: true
end
