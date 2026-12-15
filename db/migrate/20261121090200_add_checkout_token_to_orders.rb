class AddCheckoutTokenToOrders < ActiveRecord::Migration[7.2]
  def change
    add_column :orders, :checkout_token, :string
    add_index :orders, :checkout_token, unique: true
  end
end
