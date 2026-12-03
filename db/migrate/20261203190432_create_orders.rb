# Каркас: bin/rails g model Order …;
# обмеження null, значення default та індекси — власний код.
class CreateOrders < ActiveRecord::Migration[8.0]
  def change
    create_table :orders do |t|
      t.references :user, foreign_key: true
      t.string :number
      t.integer :status, null: false, default: 0
      t.string :full_name, null: false
      t.string :phone, null: false
      t.string :email
      t.integer :delivery_method, null: false, default: 0
      t.string :city
      t.string :delivery_address
      t.decimal :delivery_cost, precision: 10, scale: 2, null: false, default: 0
      t.integer :payment_method, null: false, default: 0
      t.integer :payment_status, null: false, default: 0
      t.datetime :paid_at
      t.string :card_last4
      t.string :card_brand
      t.decimal :items_total, precision: 10, scale: 2, null: false, default: 0
      t.decimal :total, precision: 10, scale: 2, null: false, default: 0
      t.text :comment

      t.timestamps
    end
    add_index :orders, :number, unique: true
  end
end
