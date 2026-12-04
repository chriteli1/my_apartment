class Office < ApplicationRecord
  has_many :office_memberships, dependent: :destroy
  has_many :users, through: :office_memberships

  validates :name, presence: true
end
