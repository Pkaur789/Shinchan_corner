class Product < ApplicationRecord
  belongs_to :category
  has_many :collection_products, dependent: :destroy
  has_many :collections, through: :collection_products

  has_one_attached :image do |attachment|
    attachment.variant :card, resize_to_limit: [ 480, 360 ]
    attachment.variant :detail, resize_to_limit: [ 960, 720 ]
  end

  validate :acceptable_image

  attribute :on_sale, :boolean, default: false

  validates :name, presence: true, uniqueness: true, length: { maximum: 120 }
  validates :description, presence: true
  validates :price_cents, numericality: { only_integer: true, greater_than: 0 }
  validates :stock, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :on_sale, inclusion: { in: [ true, false ] }

  private

  def acceptable_image
    return unless image.attached?

    unless %w[image/jpeg image/png image/webp].include?(image.blob.content_type)
      errors.add(:image, "must be JPEG, PNG, or WebP")
    end
    errors.add(:image, "must be 5 MB or smaller") if image.blob.byte_size > 5.megabytes
  end
end
