# Кошик гостя (за сесією) або покупця (FR-4).
# Каркас: bin/rails g model Cart user:references; зв'язки
# та методи кошика — власний код.
class Cart < ApplicationRecord
  belongs_to :user, optional: true
  has_many :items, -> { order(:created_at) },
           class_name: "CartItem", dependent: :destroy

  # Той самий варіант телефону збільшує кількість у позиції
  def add(variant, quantity = 1)
    item = items.find_or_initialize_by(product_variant: variant)
    quantity = [ quantity.to_i, 1 ].max
    item.quantity = item.new_record? ? quantity : item.quantity + quantity
    item.save
    item
  end

  # FR-4.4: після входу гостьовий кошик переходить до покупця
  def merge!(other)
    other.items.each do |item|
      add(item.product_variant, item.quantity).tap do |merged|
        merged.update(quantity: merged.product_variant.stock) if merged.invalid?
      end
    end
    other.destroy!
  end

  def total = items.sum(&:subtotal)

  def items_count = items.sum(&:quantity)

  def empty? = items.empty?
end
