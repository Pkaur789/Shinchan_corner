require "test_helper"

class PaymentsTest < ActionDispatch::IntegrationTest
  test "only a signed Stripe event with the right amount can mark an order paid" do
    customer = Customer.create!(username: "buyer", email: "buyer@example.com", password: "test-password")
    province = Province.create!(code: "MB", name: "Manitoba", gst: 5, pst: 7, hst: 0)
    product = products(:notebook)
    order = customer.orders.build(email: customer.email, address: "123 Demo Street",
      city: "Winnipeg", postal_code: "R3C 1A1", province_code: province.code,
      payment_session_id: "cs_test_example")
    order.order_items.build(product: product, product_name: product.name,
      unit_price_cents: product.price_cents, quantity: 1)
    order.calculate_totals(province)
    order.save!

    with_payment_test_keys do
      post stripe_webhook_path, params: event_payload(order, order.total_cents), headers: {
        "CONTENT_TYPE" => "application/json", "Stripe-Signature" => "invalid"
      }
      assert_response :bad_request

      send_stripe_event(event_payload(order, order.total_cents + 1))
      assert_response :success
      assert_equal "new", order.reload.status

      2.times do
        send_stripe_event(event_payload(order, order.total_cents))
        assert_response :success
        assert_equal "paid", order.reload.status
      end
    end
  end

  private

  def with_payment_test_keys
    previous = ENV.to_h.slice("STRIPE_SECRET_KEY", "STRIPE_WEBHOOK_SECRET")
    ENV["STRIPE_SECRET_KEY"] = "sk_test_local"
    ENV["STRIPE_WEBHOOK_SECRET"] = "whsec_local"
    yield
  ensure
    ENV.delete("STRIPE_SECRET_KEY")
    ENV.delete("STRIPE_WEBHOOK_SECRET")
    ENV.update(previous)
  end

  def event_payload(order, amount)
    {
      type: "checkout.session.completed",
      data: { object: { object: "checkout.session", id: order.payment_session_id,
                       client_reference_id: order.id.to_s, payment_status: "paid",
                       currency: "cad", amount_total: amount } }
    }.to_json
  end

  def send_stripe_event(payload)
    timestamp = Time.now.to_i
    signature = OpenSSL::HMAC.hexdigest("SHA256", ENV.fetch("STRIPE_WEBHOOK_SECRET"), "#{timestamp}.#{payload}")
    post stripe_webhook_path, params: payload, headers: {
      "CONTENT_TYPE" => "application/json", "Stripe-Signature" => "t=#{timestamp},v1=#{signature}"
    }
  end
end
