class OrdersController < ApplicationController
  before_action :authenticate_customer!

  def index
    @orders = current_customer.orders.includes(:order_items).order(created_at: :desc)
  end

  def show
    @order = current_customer.orders.includes(:order_items).find(params[:id])
  end

  def payment
    order = current_customer.orders.find(params[:id])
    return_url = order_url(order)
    url = OrderPayment.new(order).checkout(success_url: return_url, cancel_url: return_url)
    redirect_to url, allow_other_host: true, status: :see_other
  rescue Stripe::StripeError, OrderPayment::Unavailable
    redirect_to order_path(order), alert: "Payment is temporarily unavailable. Check your order before retrying.",
      status: :see_other
  end
end
