ActiveAdmin.register Order do
  actions :index, :show
  config.filters = false

  index do
    id_column
    column :email
    column :status
    column :created_at
    column("Total (CAD)") { |order| number_to_currency(order.total_cents / 100.0) }
    actions
  end

  member_action :ship, method: :patch do
    order = resource
    shipped = order.with_lock do
      if order.status == "paid"
        order.update!(status: "shipped")
      else
        false
      end
    end
    redirect_to resource_path(order), notice: shipped ? "Order marked as shipped." : "Only paid orders can be shipped.",
      status: :see_other
  end

  action_item :ship, only: :show, if: proc { resource.status == "paid" } do
    button_to "Mark as shipped", ship_admin_order_path(resource), method: :patch
  end

  show do
    attributes_table do
      row :email
      row :status
      row :address
      row :city
      row :province_code
      row :postal_code
      row :payment_session_id
      row("Total (CAD)") { |order| number_to_currency(order.total_cents / 100.0) }
    end
    panel "Order items" do
      table_for resource.order_items do
        column :product_name
        column :quantity
        column("Unit price") { |item| number_to_currency(item.unit_price_cents / 100.0) }
      end
    end
  end
end
