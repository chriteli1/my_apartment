class OfficeMembership < ApplicationRecord
  belongs_to :office
  belongs_to :user

  enum :role, {
    office_admin: "office_admin",
    manager: "manager",
    accountant: "accountant"
  }, validate: true

  validates :user_id, uniqueness: { scope: :office_id }
end
