# Каркас: bin/rails g model Cart user:references;
# обмеження null, значення default та індекси — власний код.
class CreateCarts < ActiveRecord::Migration[8.0]
  def change
    create_table :carts do |t|
      t.references :user, foreign_key: true

      t.timestamps
    end
  end
end
