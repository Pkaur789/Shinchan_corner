class OrderItem < ApplicationRecord
  belongs_to :order
  belongs_to :product, optional: true

  def line_total_cents
    quantity * unit_price_cents
  end
end
