class CartsController < ApplicationController
  def show
    @cart = session[:cart] || {}
    @products = Product.where(id: @cart.keys).order(:name).to_a
    @cart = @cart.slice(*@products.map { |product| product.id.to_s })
    session[:cart] = @cart
  end

  def create
    product = Product.find(params.require(:product_id))
    cart = session[:cart] || {}
    id = product.id.to_s
    quantity = cart.fetch(id, 0)

    if quantity >= product.stock
      redirect_to product_path(product), alert: "There is no more stock available for this item."
      return
    end

    session[:cart] = cart.merge(id => quantity + 1)
    flash[:cart_notice] = "#{product.name} added to your cart."
    redirect_to cart_path, status: :see_other
  end
  def update
    cart = session[:cart] || {}
    id = params[:id]
    return redirect_to cart_path, status: :see_other unless cart.key?(id)

    product = Product.find_by(id: id)
    quantity = Integer(params[:quantity].to_s, 10, exception: false)
    if product && quantity && quantity.between?(1, product.stock)
      session[:cart] = cart.merge(id => quantity)
      redirect_to cart_path, notice: "Quantity updated.", status: :see_other
    else
      redirect_to cart_path, alert: "Enter a quantity between 1 and the available stock.", status: :see_other
    end
  end

  def destroy
    cart = session[:cart] || {}
    session[:cart] = cart.except(params[:id])
    redirect_to cart_path, notice: "Item removed.", status: :see_other
  end
end
