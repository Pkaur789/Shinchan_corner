ActiveAdmin.register Page do
  actions :index, :show, :edit, :update
  permit_params :title, :body
  config.filters = false

  form do |f|
    f.semantic_errors
    f.inputs :title, :body
    f.actions
  end
end
