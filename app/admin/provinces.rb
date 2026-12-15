ActiveAdmin.register Province do
  actions :index, :show, :edit, :update
  permit_params :gst, :pst, :hst
  config.filters = false

  form do |f|
    f.semantic_errors
    f.inputs :gst, :pst, :hst
    f.actions
  end
end
