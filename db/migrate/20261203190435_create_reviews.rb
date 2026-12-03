# Каркас: bin/rails g model Review …;
# обмеження null, значення default та індекси — власний код.
class CreateReviews < ActiveRecord::Migration[8.0]
  def change
    create_table :reviews do |t|
      t.references :product, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.integer :rating, null: false
      t.text :body, null: false
      t.boolean :approved, null: false, default: false

      t.timestamps
    end
    add_index :reviews, %i[product_id user_id], unique: true
  end
end
