require "application_system_test_case"

class CustomerAccountsTest < ApplicationSystemTestCase
  test "a new customer can register, sign out, and sign back in" do
    visit new_customer_registration_path
    fill_in "Username", with: "shopper"
    fill_in "Email", with: "shopper@example.com"
    fill_in "Password", with: "test-password", exact: true
    fill_in "Password confirmation", with: "test-password"
    click_button "Sign up"
    assert_link "Orders"

    click_button "Sign out"
    click_link "Sign in"
    fill_in "Username", with: "shopper"
    fill_in "Password", with: "test-password"
    click_button "Log in"
    assert_link "Orders"
  end

  test "incorrect credentials keep the customer signed out" do
    Customer.create!(username: "shopper", email: "shopper@example.com", password: "test-password")
    visit new_customer_session_path
    fill_in "Username", with: "shopper"
    fill_in "Password", with: "wrong-password"
    click_button "Log in"
    assert_text "Invalid Username or password"
    assert_no_link "Orders"
  end
end
