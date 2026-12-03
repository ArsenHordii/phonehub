# Каркас: bin/rails g model Category …;
# обмеження null, значення default та індекси — власний код.
class CreateCategories < ActiveRecord::Migration[8.0]
  def change
    create_table :categories do |t|
      t.string :name, null: false
      t.string :slug, null: false
      t.integer :position, null: false, default: 0
      t.text :description

      t.timestamps
    end
    add_index :categories, :slug, unique: true
  end
end
