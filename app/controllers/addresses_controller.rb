class AddressesController < ApplicationController
  before_action :authenticate_customer!

  def edit
    @customer = current_customer
  end

  def update
    @customer = current_customer
    if @customer.update(params.require(:customer).permit(:address, :city, :postal_code, :province_id))
      redirect_to edit_address_path, notice: "Address saved.", status: :see_other
    else
      render :edit, status: :unprocessable_entity
    end
  end
end
