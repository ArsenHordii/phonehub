# Каркас: bin/rails g model Brand …;
# обмеження null, значення default та індекси — власний код.
class CreateBrands < ActiveRecord::Migration[8.0]
  def change
    create_table :brands do |t|
      t.string :name, null: false
      t.string :slug, null: false
      t.string :country

      t.timestamps
    end
    add_index :brands, :slug, unique: true
  end
end
