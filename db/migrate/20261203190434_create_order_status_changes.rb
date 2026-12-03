# Каркас: bin/rails g model OrderStatusChange …;
# обмеження null, значення default та індекси — власний код.
class CreateOrderStatusChanges < ActiveRecord::Migration[8.0]
  def change
    create_table :order_status_changes do |t|
      t.references :order, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :from_status, null: false
      t.string :to_status, null: false

      t.timestamps
    end
  end
end
