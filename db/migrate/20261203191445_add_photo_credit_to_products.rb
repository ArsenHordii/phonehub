# Каркас: bin/rails g migration AddPhotoCreditToProducts photo_credit:string;
# коментар — власний код. Підпис авторства фото (ліцензії CC BY / BY-SA).
class AddPhotoCreditToProducts < ActiveRecord::Migration[8.0]
  def change
    add_column :products, :photo_credit, :string
  end
end
