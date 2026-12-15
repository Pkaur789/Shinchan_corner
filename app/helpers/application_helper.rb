module ApplicationHelper
  def storefront_product_photo(product, size)
    photo = product.image
    return photo if photo.filename.to_s.start_with?("catalogue-")

    photo.variant(size)
  end
end
