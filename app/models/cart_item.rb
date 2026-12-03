# Позиція кошика. Каркас: bin/rails g model CartItem …;
# валідації та методи — власний код.
class CartItem < ApplicationRecord
  MAX_QUANTITY = 10

  belongs_to :cart, touch: true
  belongs_to :product_variant

  delegate :product, :price, to: :product_variant

  validates :quantity, numericality: { only_integer: true,
                                       in: 1..MAX_QUANTITY }
  validate :within_stock

  def subtotal = price * quantity

  private
    # FR-4.2: не більше, ніж є на складі
    def within_stock
      return if product_variant.nil? || quantity.to_i <= product_variant.stock
      errors.add(:quantity, :exceeds_stock, count: product_variant.stock)
    end
end
