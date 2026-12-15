require "test_helper"

class AccountsAndAdminTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test "customers register and sign in using their username" do
    get new_customer_registration_path
    assert_response :success
    assert_select 'input[name="customer[username]"]'

    assert_difference "Customer.count", 1 do
      post customer_registration_path, params: {
        customer: { username: "shopper", email: "shopper@example.com",
                    password: "test-password", password_confirmation: "test-password" }
      }
    end
    assert_response :redirect
    customer = Customer.find_by!(username: "shopper")
    refute_equal "test-password", customer.encrypted_password

    delete destroy_customer_session_path
    get orders_path
    assert_redirected_to new_customer_session_path
    get new_customer_session_path
    assert_select 'input[name="customer[username]"]'
    post customer_session_path, params: { customer: { username: "shopper", password: "test-password" } }
    get orders_path
    assert_response :success
  end

  test "admin dashboard and commerce pages render with the filters disabled" do
    sign_in admin_users(:primary)
    [ admin_dashboard_path, admin_products_path, admin_categories_path, admin_admin_users_path,
      admin_orders_path, admin_pages_path, admin_provinces_path, admin_collections_path ].each do |path|
      get path
      assert_response :success, "Expected #{path} to render"
    end
  end

  test "admin uploads an image and both storefront image sizes are available" do
    sign_in admin_users(:primary)
    product = products(:notebook)
    file = Rack::Test::UploadedFile.new(Rails.root.join("public/icon.png"), "image/png")
    patch admin_product_path(product), params: { product: { image: file } }
    assert_response :redirect
    assert product.reload.image.attached?

    %i[card detail].each do |variant|
      blob = product.image.variant(variant).processed
      assert blob.image.attached?
    end
    get product_path(product)
    assert_select ".detail-photo"
  end
end
