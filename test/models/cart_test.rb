require "test_helper"

# Модульні тести кошика (FR-4.1–FR-4.4) — власний код
class CartTest < ActiveSupport::TestCase
  setup { @cart = Cart.create! }

  test "повторне додавання збільшує кількість" do
    @cart.add(product_variants(:galaxy_128), 1)
    @cart.add(product_variants(:galaxy_128), 2)
    assert_equal 1, @cart.items.count
    assert_equal 3, @cart.items_count
    assert_equal 3 * 12_999, @cart.total
  end

  test "не можна покласти більше, ніж є на складі" do
    item = @cart.add(product_variants(:nokia_black), 2)
    assert_not item.persisted?
    assert item.errors.added?(:quantity, :exceeds_stock, count: 1)
  end

  test "кількість обмежена 1..10" do
    item = @cart.add(product_variants(:galaxy_128), 11)
    assert_includes item.errors.full_messages, "Кількість має бути в межах 1..10"
  end

  test "гостьовий кошик зливається з кошиком користувача" do
    guest = Cart.create!
    guest.add(product_variants(:iphone_256), 2)
    guest.add(product_variants(:galaxy_128), 1)
    own = Cart.create!(user: users(:taras))
    own.add(product_variants(:iphone_256), 1)

    own.merge!(guest)
    # 1 + 2 = 3, але на складі лише 2 — кількість обмежується залишком
    assert_equal 2, own.items.find_by(product_variant: product_variants(:iphone_256)).quantity
    assert_equal 3, own.reload.items_count
  end
end
