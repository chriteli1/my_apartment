class User < ApplicationRecord
  has_secure_password

  has_many :office_memberships, dependent: :destroy
  has_many :offices, through: :office_memberships
end
