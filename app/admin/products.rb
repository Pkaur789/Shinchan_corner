ActiveAdmin.register Product do
  permit_params :name, :description, :price_cents, :stock, :on_sale, :category_id, :image
  config.filters = false

  index do
    selectable_column
    id_column
    column :name
    column :category
    column("Price (CAD)") { |product| number_to_currency(product.price_cents / 100.0) }
    column :stock
    column :on_sale
    actions
  end

  form do |f|
    f.semantic_errors
    f.inputs do
      f.input :name
      f.input :description
      f.input :category, collection: Category.order(:name)
      f.input :price_cents, label: "Price in cents", hint: "Enter 1999 for $19.99 CAD"
      f.input :stock
      f.input :on_sale
      f.input :image, as: :file, input_html: { accept: "image/jpeg,image/png,image/webp" }
    end
    f.actions
  end
end
