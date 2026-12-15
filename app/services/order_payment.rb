class OrderPayment
  class Unavailable < StandardError; end

  def initialize(order)
    @order = order
  end

  def self.enabled?
    ENV["STRIPE_SECRET_KEY"].to_s.start_with?("sk_test_") &&
      ENV["STRIPE_WEBHOOK_SECRET"].to_s.start_with?("whsec_")
  end

  def checkout(success_url:, cancel_url:)
    raise Unavailable unless self.class.enabled?

    @order.with_lock do
      raise Unavailable unless @order.status == "new"

      previous = @order.payment_session_id
      if previous
        session = Stripe::Checkout::Session.retrieve(previous, api_key: ENV.fetch("STRIPE_SECRET_KEY"))
        return session.url if session.status == "open" && session.url.present?
        raise Unavailable unless session.status == "expired"
      end

      session = Stripe::Checkout::Session.create({
        mode: "payment",
        payment_method_types: [ "card" ],
        client_reference_id: @order.id.to_s,
        customer_email: @order.email,
        success_url: success_url,
        cancel_url: cancel_url,
        line_items: [ {
          quantity: 1,
          price_data: {
            currency: "cad",
            unit_amount: @order.total_cents,
            product_data: { name: "Shinchan Corner invoice ##{@order.id}" }
          }
        } ]
      }, api_key: ENV.fetch("STRIPE_SECRET_KEY"),
        idempotency_key: "shinchan-order-#{@order.id}-#{@order.created_at.to_f}-#{previous || 'first'}")
      @order.update!(payment_session_id: session.id)
      session.url
    end
  end

  def self.record_completed_session(session)
    return unless session.payment_status == "paid" && session.currency == "cad"

    order = Order.find_by(payment_session_id: session.id)
    return unless order && order.id.to_s == session.client_reference_id && order.total_cents == session.amount_total

    order.with_lock { order.update!(status: "paid") if order.status == "new" }
  end
end
