# Каркас: bin/rails g model ProductVariant …;
# обмеження null, значення default та індекси — власний код.
class CreateProductVariants < ActiveRecord::Migration[8.0]
  def change
    create_table :product_variants do |t|
      t.references :product, null: false, foreign_key: true
      t.integer :storage_gb
      t.string :color, null: false
      t.string :color_hex
      t.decimal :price, precision: 10, scale: 2, null: false
      t.decimal :old_price, precision: 10, scale: 2
      t.integer :stock, null: false, default: 0
      t.string :sku, null: false

      t.timestamps
    end
    add_index :product_variants, :sku, unique: true
    add_index :product_variants, %i[product_id storage_gb color], unique: true
  end
end
