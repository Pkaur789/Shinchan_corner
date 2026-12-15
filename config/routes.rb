Rails.application.routes.draw do
  root "storefront#index"
  get "categories/:id", to: "storefront#category", as: :store_category
  resources :products, only: :show, controller: "storefront"
  resource :cart, only: [ :show, :create ], controller: "carts"
  patch "cart/items/:id", to: "carts#update", as: :cart_update_item
  delete "cart/items/:id", to: "carts#destroy", as: :cart_remove_item
  devise_for :customers, controllers: { registrations: "customers/registrations" }
  resource :address, only: [ :edit, :update ]
  resource :checkout, only: [ :new, :create ]
  post "checkout/review", to: "checkouts#review", as: :review_checkout
  resources :orders, only: [ :index, :show ] do
    post :payment, on: :member
  end
  post "stripe/webhook", to: "stripe_webhooks#create"
  get "information/:slug", to: "pages#show", as: :information
  devise_for :admin_users, ActiveAdmin::Devise.config
  ActiveAdmin.routes(self)
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/*
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest

  # Defines the root path route ("/")
  # root "posts#index"
end
