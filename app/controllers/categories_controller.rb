class CategoriesController < ApplicationController
  def show
    @category = Category.find(params[:id])
    @products = @category.products.includes(:category).order(:name, :id)
                         .page(params[:page]).per(12)
    render "products/category"
  end
end
