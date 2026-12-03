# Каркас: bin/rails g model FeedbackMessage …;
# обмеження null, значення default та індекси — власний код.
class CreateFeedbackMessages < ActiveRecord::Migration[8.0]
  def change
    create_table :feedback_messages do |t|
      t.references :user, foreign_key: true
      t.string :name, null: false
      t.string :email, null: false
      t.string :subject, null: false
      t.text :body, null: false
      t.integer :status, null: false, default: 0
      t.text :reply
      t.datetime :replied_at

      t.timestamps
    end
  end
end
