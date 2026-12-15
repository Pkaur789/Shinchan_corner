class Order < ApplicationRecord
  TAXES = %i[gst pst hst].freeze

  belongs_to :customer
  has_many :order_items, dependent: :destroy
  has_many :products, through: :order_items

  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :address, :city, :province_code, presence: true
  validates :address, :city, length: { maximum: 150 }
  validates :postal_code, format: { with: /\A[A-Z]\d[A-Z] ?\d[A-Z]\d\z/i }
  validates :status, inclusion: { in: %w[new paid shipped] }
  validates :checkout_token, format: { with: /\A[0-9a-f-]{36}\z/ }, allow_nil: true
  validates :payment_session_id, uniqueness: true, allow_nil: true
  validates :subtotal_cents, :total_cents, :gst_cents, :pst_cents, :hst_cents,
    numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :gst_rate, :pst_rate, :hst_rate, numericality: { in: 0..100 }

  def calculate_totals(province)
    self.subtotal_cents = order_items.sum(&:line_total_cents)
    self.total_cents = subtotal_cents
    TAXES.each do |tax|
      rate = province.public_send(tax)
      cents = (subtotal_cents * rate / 100).round
      self["#{tax}_rate"] = rate
      self["#{tax}_cents"] = cents
      self.total_cents += cents
    end
  end
end
