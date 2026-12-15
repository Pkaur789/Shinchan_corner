class Collection < ApplicationRecord
  has_many :collection_products, dependent: :destroy
  has_many :products, through: :collection_products

  validates :name, presence: true, uniqueness: true
end
