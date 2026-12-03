# Каркас: bin/rails g migration AddProfileToUsers …;
# обмеження null, значення default та індекси — власний код.
class AddProfileToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :name, :string, null: false, default: ""
    add_column :users, :phone, :string, null: false, default: ""
    add_column :users, :role, :integer, null: false, default: 0
  end
end
