# Каркас: bin/rails g model CartItem …;
# обмеження null, значення default та індекси — власний код.
class CreateCartItems < ActiveRecord::Migration[8.0]
  def change
    create_table :cart_items do |t|
      t.references :cart, null: false, foreign_key: true
      t.references :product_variant, null: false, foreign_key: true
      t.integer :quantity, null: false, default: 1

      t.timestamps
    end
    add_index :cart_items, %i[cart_id product_variant_id], unique: true
  end
end
