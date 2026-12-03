# Позиція замовлення зі знімком назви та ціни на момент
# покупки. Каркас: bin/rails g model OrderItem …; валідації
# та методи — власний код.
class OrderItem < ApplicationRecord
  belongs_to :order
  belongs_to :product_variant

  validates :product_name, presence: true
  validates :unit_price, numericality: { greater_than: 0 }
  validates :quantity, numericality: { only_integer: true,
                                       in: 1..CartItem::MAX_QUANTITY }

  def product = product_variant.product

  def subtotal = unit_price * quantity
end
