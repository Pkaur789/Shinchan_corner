class StorefrontController < ApplicationController
  def index
    @categories = Category.order(:name)
    @query = params[:q].to_s.strip
    products = Product.all

    if @query.present?
      pattern = "%#{Product.sanitize_sql_like(@query.downcase)}%"
      products = products.where("LOWER(name) LIKE :term ESCAPE :escape OR LOWER(description) LIKE :term ESCAPE :escape", term: pattern, escape: "\\")
    end

    products = products.where(category_id: params[:category_id]) if params[:category_id].present?

    case params[:filter]
    when "sale"
      products = products.where(on_sale: true)
    when "new"
      products = products.where(created_at: 3.days.ago..Time.current)
    end

    @products = paginated(products)
  end

  def category
    @category = Category.find(params[:id])
    @products = paginated(@category.products)
    render :category
  end

  def show
    @product = Product.find(params[:id])
  end

  private

  def paginated(products)
    products.with_attached_image.includes(:category).order(:name, :id).page(params[:page]).per(12)
  end
end
