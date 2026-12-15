ActiveAdmin.register Category do
  permit_params :name
  config.filters = false

  form do |f|
    f.semantic_errors
    f.inputs do
      f.input :name
    end
    f.actions
  end
end
