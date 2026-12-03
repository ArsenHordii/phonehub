require "test_helper"

# Модульні тести моделі ProductVariant (FR-2.2) — власний код
class ProductVariantTest < ActiveSupport::TestCase
  test "підпис варіанта й обсягу пам'яті" do
    assert_equal "128 ГБ, Чорний", product_variants(:iphone_128).label
    assert_equal "1 ТБ", ProductVariant.storage_label(1024)
    assert_equal "Чорний", product_variants(:nokia_black).label
  end

  test "знижка у відсотках" do
    variant = product_variants(:iphone_128)
    assert variant.discount?
    assert_equal 9, variant.discount_percent
    assert_not product_variants(:iphone_256).discount?
  end

  test "стара ціна має бути більшою за поточну" do
    variant = product_variants(:iphone_256)
    variant.old_price = 30_000
    assert_not variant.valid?
    assert_includes variant.errors.full_messages, "Стара ціна має бути більше за поточну ціну"
  end

  test "ціна обов'язкова й додатна, залишок не від'ємний" do
    variant = ProductVariant.new(product: products(:galaxy), color: "Синій", stock: -1)
    assert_not variant.valid?
    assert variant.errors.added?(:price, :blank)
    assert variant.errors.of_kind?(:stock, :greater_than_or_equal_to)
  end

  test "артикул генерується автоматично" do
    variant = products(:galaxy).variants.create!(storage_gb: 256, color: "Білий",
                                                 price: 14_999, stock: 1)
    assert_match(/\APH-[A-Z0-9]{8}\z/, variant.sku)
  end
end
