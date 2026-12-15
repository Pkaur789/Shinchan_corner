class CheckoutsController < ApplicationController
  before_action :authenticate_customer!
  before_action :load_cart

  def new
    @shipping = current_customer
  end

  def review
    assign_shipping
    @order = build_order(@products)

    if @order&.valid?
      render :review
    else
      copy_order_errors(@order)
      render :new, status: :unprocessable_entity
    end
  end

  def create
    assign_shipping
    token = session[:checkout_token]
    previous_order = current_customer.orders.find_by(checkout_token: token)
    return finish_checkout(previous_order) if previous_order

    order = Order.transaction do
      candidate = build_order(Product.lock.where(id: @cart.keys))
      raise ActiveRecord::Rollback unless candidate

      candidate.checkout_token = token
      candidate.save!
      @shipping.save!
      candidate.order_items.each do |item|
        product = item.product
        updated = Product.where(id: product.id, stock: product.stock)
          .update_all(stock: product.stock - item.quantity, updated_at: Time.current)
        if updated != 1
          @shipping.errors.add(:base, "Stock changed. Review the quantities in your cart.")
          raise ActiveRecord::Rollback
        end
      end
      candidate
    end

    if order
      finish_checkout(order)
    else
      render :new, status: :unprocessable_entity
    end
  rescue ActiveRecord::RecordNotUnique
    existing = current_customer.orders.find_by(checkout_token: token)
    raise unless existing

    finish_checkout(existing)
  rescue ActiveRecord::RecordInvalid => error
    copy_order_errors(error.record) unless error.record == @shipping
    render :new, status: :unprocessable_entity
  rescue ActiveRecord::StatementInvalid => error
    raise unless error.cause.is_a?(SQLite3::BusyException)

    @shipping.errors.add(:base, "Another order is processing. Please review your cart and try again.")
    render :new, status: :service_unavailable
  end

  private

  def load_cart
    session[:checkout_token] ||= SecureRandom.uuid
    @cart = session[:cart] || {}
    @products = Product.where(id: @cart.keys).order(:name)
    redirect_to cart_path, alert: "Add an item before checking out." if @cart.empty?
  end

  def finish_checkout(order)
    session.delete(:cart)
    session.delete(:checkout_token)
    redirect_to order_path(order), notice: "Order placed.", status: :see_other
  end

  def assign_shipping
    @shipping = current_customer
    @shipping.assign_attributes(params.require(:customer).permit(:address, :city, :postal_code, :province_id))
  end

  def build_order(products)
    province = @shipping.province
    unless province
      @shipping.errors.add(:province, "must be selected")
      return
    end

    products_by_id = products.index_by { |product| product.id.to_s }
    if @cart.any? { |id, quantity| !products_by_id[id] || quantity > products_by_id[id].stock || quantity < 1 }
      @shipping.errors.add(:base, "Stock changed. Review the quantities in your cart.")
      return
    end

    order = current_customer.orders.build(email: current_customer.email, address: @shipping.address,
      city: @shipping.city, postal_code: @shipping.postal_code, province_code: province.code)
    @cart.each do |id, quantity|
      product = products_by_id.fetch(id)
      order.order_items.build(product: product, product_name: product.name,
        unit_price_cents: product.price_cents, quantity: quantity)
    end
    order.calculate_totals(province)
    order
  end

  def copy_order_errors(record)
    return unless record

    record.errors.full_messages.each { |message| @shipping.errors.add(:base, message) }
  end
end
