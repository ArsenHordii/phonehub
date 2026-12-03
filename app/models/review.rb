# Відгук про телефон з оцінкою 1–5 (FR-5).
# Каркас: bin/rails g model Review …; валідації, скоупи
# та перевірка покупки — власний код.
class Review < ApplicationRecord
  belongs_to :product
  belongs_to :user

  validates :rating, inclusion: { in: 1..5 }
  validates :body, presence: true, length: { minimum: 10, maximum: 1000 }
  validates :product_id, uniqueness: { scope: :user_id,
                                       message: :already_reviewed }
  validate :product_purchased, on: :create

  scope :approved, -> { where(approved: true) }
  scope :pending, -> { where(approved: false) }
  scope :recent, -> { order(created_at: :desc) }

  private
    # FR-5.1: відгук залишає лише покупець цього телефону
    def product_purchased
      return if user.nil? || product.nil? || user.purchased?(product)
      errors.add(:base, :not_purchased)
    end
end
