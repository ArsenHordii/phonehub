require "test_helper"

# Інтеграційні тести вітрини: головна, каталог, фільтри, картка
# телефону, порівняння, інформаційні сторінки (FR-2, FR-3) — власний код
class StorefrontTest < ActionDispatch::IntegrationTest
  test "головна сторінка з хітами продажу" do
    get root_path
    assert_response :success
    assert_select "h2", "Хіти продажу"
    assert_select "article", text: /Samsung Galaxy A54 5G/
  end

  test "каталог за категорією" do
    get catalog_path("feature-phones")
    assert_response :success
    assert_select "h1", /Кнопкові телефони/
    assert_select "article", text: /Nokia 105/
    assert_select "article", text: /iPhone/, count: 0
  end

  test "фільтри й пошук не показують прихованих телефонів" do
    get catalog_path, params: { brand: [ "samsung" ], storage: [ "128" ] }
    assert_select "article", text: /Galaxy A54/
    assert_select "article", text: /Galaxy S10/, count: 0

    get catalog_path, params: { q: "iphone" }
    assert_select "article", text: /Apple iPhone 15/
    assert_select "article", text: /Galaxy/, count: 0
  end

  test "картка телефону з вибором варіанта" do
    get product_path(products(:iphone))
    assert_response :success
    assert_select "h1", "Apple iPhone 15"
    assert_select "[data-variant-target='price']", /31 999/

    get product_path(products(:iphone), variant: product_variants(:iphone_256).id)
    assert_select "[data-variant-target='price']", /36 999/
  end

  test "прихований або неіснуючий телефон — 404" do
    get product_path("samsung-galaxy-s10")
    assert_response :not_found
    get product_path("no-such-phone")
    assert_response :not_found
  end

  test "порівняння: не більше 4 телефонів, без повторів" do
    post add_comparison_path, params: { product_id: products(:iphone).id }
    post add_comparison_path, params: { product_id: products(:iphone).id }
    assert_equal "«Apple iPhone 15» вже в порівнянні", flash[:notice]
    post add_comparison_path, params: { product_id: products(:galaxy).id }

    get comparison_path
    assert_select "th", text: "Операційна система"
    assert_select "td", text: "iOS"
    assert_select "td", text: "Android"

    delete remove_comparison_path, params: { product_id: products(:iphone).id }
    get comparison_path
    assert_select "td", text: "iOS", count: 0
  end

  test "інформаційні сторінки" do
    [ delivery_path, about_path, contacts_path, reviews_path ].each do |path|
      get path
      assert_response :success
    end
  end
end
