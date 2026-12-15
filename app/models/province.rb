class Province < ApplicationRecord
  validates :code, format: { with: /\A[A-Z]{2}\z/ }, uniqueness: true
  validates :name, presence: true
  validates :gst, :pst, :hst, numericality: { in: 0..100 }
end
