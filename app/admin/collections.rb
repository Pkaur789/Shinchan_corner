ActiveAdmin.register Collection do
  permit_params :name, product_ids: []
  config.filters = false

  form do |f|
    f.semantic_errors
    f.inputs do
      f.input :name
      f.input :products, as: :check_boxes, collection: Product.order(:name)
    end
    f.actions
  end
end
