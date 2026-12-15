require "test_helper"

class ShoppingTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @product = products(:notebook)
    @province = Province.create!(code: "MB", name: "Manitoba", gst: 5, pst: 7, hst: 0)
    @customer = Customer.create!(username: "customer", email: "customer@example.com", password: "test-password")
  end

  test "search limits results by category" do
    get root_path, params: { q: "Picnic", category_id: categories(:stationery).id }
    assert_response :success
    assert_select ".product-card h3", text: "Picnic Notebook"
    assert_select ".product-card h3", text: "Picnic Plush", count: 0
  end

  test "cart edits flow through to checkout and a historical invoice" do
    sign_in @customer
    post cart_path, params: { product_id: @product.id }
    assert_redirected_to cart_path
    follow_redirect!
    assert_select "[role=status]", text: /added to your cart/

    post cart_path, params: { product_id: products(:plush).id }
    delete cart_remove_item_path(products(:plush))
    patch cart_update_item_path(@product), params: { quantity: 2 }
    assert_redirected_to cart_path

    assert_no_difference "Order.count" do
      post review_checkout_path, params: { customer: shipping }
    end
    assert_response :success
    assert_select "h1", text: "Review your order"
    assert_select "dd", text: "$22.40 CAD"

    assert_difference "Order.count", 1 do
      post checkout_path, params: { customer: shipping }
    end
    order = @customer.orders.sole
    assert_redirected_to order_path(order)
    assert_equal 2, order.order_items.sole.quantity
    assert_equal 2240, order.total_cents
    assert_equal @province, @customer.reload.province
    assert_equal 8, @product.reload.stock

    @product.update!(price_cents: 9000)
    @province.update!(pst: 9)
    follow_redirect!
    assert_response :success
    assert_select "dd", text: "$22.40 CAD"
    assert_equal 1000, order.order_items.sole.unit_price_cents
    assert_equal 7, order.reload.pst_rate

    sign_out @customer
    sign_in Customer.create!(username: "other", email: "other@example.com", password: "test-password")
    get order_path(order)
    assert_response :not_found
  end

  test "invalid shipping address leaves the cart and stock available" do
    sign_in @customer
    post cart_path, params: { product_id: @product.id }
    assert_no_difference "Order.count" do
      post checkout_path, params: { customer: shipping.merge(postal_code: "invalid") }
    end
    assert_response :unprocessable_entity
    assert_equal 10, @product.reload.stock
    get cart_path
    assert_select ".cart-items li", count: 1
  end

  private

  def shipping
    { address: "123 Demo Street", city: "Winnipeg", postal_code: "R3C 1A1", province_id: @province.id }
  end
end
