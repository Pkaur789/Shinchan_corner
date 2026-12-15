class CreateCommerceRecords < ActiveRecord::Migration[7.2]
  def change
    create_table :provinces do |t|
      t.string :code, null: false
      t.string :name, null: false
      %i[gst pst hst].each { |tax| t.decimal tax, precision: 6, scale: 3, null: false, default: 0 }
    end
    add_index :provinces, :code, unique: true

    create_table :customers do |t|
      t.string :username, null: false
      t.string :email, null: false
      t.string :encrypted_password, null: false
      t.references :province, foreign_key: true
      t.string :address
      t.string :city
      t.string :postal_code
      t.timestamps
    end
    add_index :customers, :email, unique: true
    add_index :customers, :username, unique: true

    create_table :orders do |t|
      t.references :customer, null: false, foreign_key: true
      %i[email address city postal_code province_code].each { |field| t.string field, null: false }
      t.string :status, null: false, default: "new"
      %i[gst pst hst].each do |tax|
        t.decimal "#{tax}_rate", precision: 6, scale: 3, null: false
        t.integer "#{tax}_cents", null: false
      end
      t.integer :subtotal_cents, null: false
      t.integer :total_cents, null: false
      t.string :payment_session_id
      t.timestamps
    end
    add_index :orders, :payment_session_id, unique: true

    create_table :order_items do |t|
      t.references :order, null: false, foreign_key: true
      t.references :product, foreign_key: { on_delete: :nullify }
      t.string :product_name, null: false
      t.integer :unit_price_cents, null: false
      t.integer :quantity, null: false
    end

    create_table :pages do |t|
      t.string :slug, null: false
      t.string :title, null: false
      t.text :body, null: false
      t.timestamps
    end
    add_index :pages, :slug, unique: true

    create_table :collections do |t|
      t.string :name, null: false
    end
    add_index :collections, :name, unique: true
    create_table :collection_products do |t|
      t.references :collection, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
      t.index %i[collection_id product_id], unique: true
    end
  end
end
