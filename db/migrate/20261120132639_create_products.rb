class CreateProducts < ActiveRecord::Migration[7.2]
  def change
    create_table :products do |t|
      t.string :name
      t.text :description
      t.integer :price_cents
      t.integer :stock
      t.boolean :on_sale
      t.references :category, null: false, foreign_key: true

      t.timestamps
    end
    add_index :products, :name, unique: true
  end
end
