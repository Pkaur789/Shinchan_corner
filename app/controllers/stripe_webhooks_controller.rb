class StripeWebhooksController < ApplicationController
  skip_forgery_protection only: :create

  def create
    return head :service_unavailable unless OrderPayment.enabled?

    event = Stripe::Webhook.construct_event(request.raw_post, request.headers["Stripe-Signature"].to_s,
      ENV.fetch("STRIPE_WEBHOOK_SECRET"))
    OrderPayment.record_completed_session(event.data.object) if event.type == "checkout.session.completed"
    head :ok
  rescue JSON::ParserError, Stripe::SignatureVerificationError
    head :bad_request
  end
end
