require "test_helper"

# Модульні тести моделі Product (FR-2, FR-3, FR-7.1) — власний код
class ProductTest < ActiveSupport::TestCase
  def build_product(name, **attrs)
    Product.new(name:, category: categories(:smartphones), brand: brands(:samsung),
                variants_attributes: [ { storage_gb: 128, color: "Чорний",
                                         price: 9999, stock: 3 } ], **attrs)
  end

  test "адреса (slug) утворюється з назви з транслітерацією" do
    product = build_product("Нокія Тест 2")
    assert product.save
    assert_equal "nokiia-test-2", product.slug
  end

  test "за однакових назв slug отримує суфікс" do
    product = build_product("Apple iPhone 15")
    assert product.save
    assert_equal "apple-iphone-15-2", product.slug
  end

  test "телефон без варіантів не зберігається" do
    product = build_product("Без варіантів", variants_attributes: [])
    product.variants = []
    assert_not product.valid?
    assert product.errors.added?(:variants, :blank)
  end

  test "комбінація пам'ять + колір не повторюється" do
    product = build_product("Дублікат")
    product.variants.build(storage_gb: 128, color: " чорний ", price: 10_999, stock: 1)
    assert_not product.valid?
    assert product.errors.added?(:variants, :duplicated)
  end

  test "мінімальна ціна кешується при збереженні" do
    product = build_product("Кеш ціни")
    product.variants.build(storage_gb: 256, color: "Чорний", price: 7999, stock: 1)
    product.save!
    assert_equal 7999, product.min_price
  end

  test "фото приймаються лише як зображення" do
    product = build_product("З файлом")
    product.photos.attach(io: file_fixture("notes.txt").open, filename: "notes.txt",
                          content_type: "text/plain")
    assert_not product.valid?
    assert product.errors.added?(:photos, :invalid_image)
  end

  test "варіант за замовчуванням — найдешевший з наявних" do
    assert_equal product_variants(:iphone_128), products(:iphone).default_variant
    product_variants(:iphone_128).update!(stock: 0)
    assert_equal product_variants(:iphone_256), products(:iphone).reload.default_variant
  end

  test "фільтри каталогу" do
    assert_equal [ products(:iphone) ], Product.active.with_brands([ "apple" ]).to_a
    assert_equal [ products(:iphone) ], Product.active.with_storage([ 256 ]).to_a
    assert_equal [ products(:nokia) ], Product.active.price_between(nil, 1000).to_a
    assert_equal [ products(:galaxy) ], Product.active.search("exynos").to_a
    assert_equal %w[iphone galaxy nokia].map { products(_1.to_sym) }.sort,
                 Product.active.with_nfc("0").to_a.sort
    assert_not_includes Product.active, products(:hidden)
  end

  test "сортування: дешевші, дорожчі, популярні" do
    scope = Product.active
    assert_equal products(:nokia), scope.sorted("cheap").first
    assert_equal products(:iphone), scope.sorted("expensive").first
    assert_equal products(:galaxy), scope.sorted("popular").first
  end

  test "варіант, що є в замовленнях, не видаляється" do
    product = products(:iphone)
    assert product.ordered?
    assert_not product.update(variants_attributes: [ { id: product_variants(:iphone_128).id,
                                                       _destroy: "1" } ])
    assert product.errors.added?(:variants, :ordered)
    assert ProductVariant.exists?(product_variants(:iphone_128).id)
  end

  test "рейтинг рахується лише за схваленими відгуками" do
    assert_equal 5.0, products(:iphone).rating
    assert_nil products(:galaxy).rating
  end
end
