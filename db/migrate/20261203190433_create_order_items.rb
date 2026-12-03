# Каркас: bin/rails g model OrderItem …;
# обмеження null, значення default та індекси — власний код.
class CreateOrderItems < ActiveRecord::Migration[8.0]
  def change
    create_table :order_items do |t|
      t.references :order, null: false, foreign_key: true
      t.references :product_variant, null: false, foreign_key: true
      t.string :product_name, null: false
      t.string :variant_label
      t.decimal :unit_price, precision: 10, scale: 2, null: false
      t.integer :quantity, null: false, default: 1

      t.timestamps
    end
  end
end
