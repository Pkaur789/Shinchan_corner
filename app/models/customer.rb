class Customer < ApplicationRecord
  devise :database_authenticatable, :registerable, :validatable,
    authentication_keys: [ :username ], case_insensitive_keys: [ :email, :username ], strip_whitespace_keys: [ :email, :username ]

  belongs_to :province, optional: true
  has_many :orders, dependent: :restrict_with_error

  validates :username, format: { with: /\A[a-z0-9_]{3,30}\z/i }, uniqueness: { case_sensitive: false }
  validates :address, :city, length: { maximum: 150 }, allow_blank: true
  validates :postal_code, format: { with: /\A[A-Z]\d[A-Z] ?\d[A-Z]\d\z/i }, allow_blank: true
end
