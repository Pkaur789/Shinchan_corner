module Customers
  class RegistrationsController < Devise::RegistrationsController
    before_action :permit_email, only: :create

    private

    def permit_email
      devise_parameter_sanitizer.permit(:sign_up, keys: [ :email ])
    end
  end
end
