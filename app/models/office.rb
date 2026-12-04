class Office < ApplicationRecord
  has_many :office_memberships, dependent: :destroy
  has_many :users, through: :office_memberships
  has_many :buildings, inverse_of: :office

  validates :name, presence: true
end
