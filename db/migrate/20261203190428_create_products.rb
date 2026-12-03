# Каркас: bin/rails g model Product …;
# обмеження null, значення default та індекси — власний код.
class CreateProducts < ActiveRecord::Migration[8.0]
  def change
    create_table :products do |t|
      t.references :category, null: false, foreign_key: true
      t.references :brand, null: false, foreign_key: true
      t.string :name, null: false
      t.string :slug, null: false
      t.text :description
      t.string :os
      t.decimal :screen_size, precision: 4, scale: 2
      t.string :display_type
      t.string :resolution
      t.string :processor
      t.integer :ram_gb
      t.integer :main_camera_mp
      t.integer :front_camera_mp
      t.integer :battery_mah
      t.integer :sim_count
      t.boolean :nfc, null: false, default: false
      t.integer :release_year
      t.decimal :min_price, precision: 10, scale: 2, null: false, default: 0
      t.boolean :active, null: false, default: true
      t.integer :sales_count, null: false, default: 0

      t.timestamps
    end
    add_index :products, :slug, unique: true
  end
end
