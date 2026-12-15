class ProductsController < ApplicationController
  def index
    @categories = Category.order(:name)
    @keyword = params[:q].to_s.strip
    @selected_category = @categories.find_by(id: params[:category_id])
    @filter = params[:filter].to_s

    products = Product.includes(:category)
    products = products.where(category: @selected_category) if @selected_category

    if @keyword.present?
      pattern = "%#{Product.sanitize_sql_like(@keyword.downcase)}%"
      products = products.where(
        "LOWER(products.name) LIKE :pattern OR LOWER(products.description) LIKE :pattern",
        pattern: pattern
      )
    end

    case @filter
    when "sale"
      products = products.where(on_sale: true)
    when "new"
      products = products.where(created_at: 3.days.ago..Time.current)
    end

    @products = products.order(:name, :id).page(params[:page]).per(12)
  end

  def show
    @product = Product.find(params[:id])
  end
end
