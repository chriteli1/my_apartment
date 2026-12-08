require "openssl"

class User < ApplicationRecord
  has_secure_password

  generates_token_for :password_reset, expires_in: 15.minutes do
    OpenSSL::HMAC.hexdigest("SHA256", Rails.application.secret_key_base, password_digest)
  end

  has_many :office_memberships, dependent: :destroy
  has_many :offices, through: :office_memberships
  has_many :resident_apartments, class_name: "Apartment", foreign_key: :resident_id,
    inverse_of: :resident, dependent: :restrict_with_error

  before_validation :normalize_email

  validates :email, presence: true, uniqueness: { case_sensitive: false }
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true

  private

  def normalize_email
    self.email = email.to_s.strip.downcase
  end
end
