require "test_helper"

# Інтеграційні тести панелі керування: доступ за ролями,
# замовлення, телефони з варіантами й фото, модерація (FR-7, NFR-3)
# — власний код
class AdminTest < ActionDispatch::IntegrationTest
  test "гостя і покупця не пускає до панелі" do
    get admin_root_path
    assert_redirected_to new_session_path

    sign_in_as users(:olena)
    get admin_orders_path
    assert_redirected_to root_path
    assert_equal "Розділ доступний лише працівникам магазину.", flash[:alert]
  end

  test "менеджер бачить усі розділи панелі" do
    sign_in_as users(:manager)
    [ admin_root_path, admin_orders_path, admin_order_path(orders(:olena_completed)),
      admin_products_path, new_admin_product_path, edit_admin_product_path(products(:iphone)),
      admin_reviews_path, admin_feedback_messages_path,
      admin_feedback_message_path(feedback_messages(:question)), admin_users_path ].each do |path|
      get path
      assert_response :success, path
    end
  end

  test "менеджер змінює статус; недопустимий перехід відхиляється" do
    add_to_cart product_variants(:galaxy_128)
    post orders_path, params: { order: order_params }
    order = Order.last

    sign_in_as users(:manager)
    patch admin_order_path(order), params: { order: { status: "completed" } }
    assert_equal "Такий перехід статусу неможливий.", flash[:alert]
    patch admin_order_path(order), params: { order: { status: "confirmed" } }
    assert order.reload.confirmed?
    assert_equal users(:manager), order.status_changes.last.user
  end

  test "менеджер додає телефон з варіантами й фото" do
    sign_in_as users(:manager)
    assert_difference -> { Product.count } => 1, -> { ProductVariant.count } => 2 do
      post admin_products_path, params: { product: {
        name: "Motorola Edge 50", category_id: categories(:smartphones).id,
        brand_id: brands(:samsung).id, os: "Android", ram_gb: 8, active: "1",
        photos: [ fixture_file_upload("phone.jpg", "image/jpeg") ],
        variants_attributes: {
          "0" => { storage_gb: 256, color: "Зелений", price: 17_999, stock: 4 },
          "1" => { storage_gb: 512, color: "Зелений", price: 19_999, stock: 2 } } } }
    end
    product = Product.last
    assert_redirected_to edit_admin_product_path(product)
    assert_equal "motorola-edge-50", product.slug
    assert_equal 1, product.photos.count
    assert_equal 17_999, product.min_price
  end

  test "редагування варіантів: додати, змінити, видалити" do
    sign_in_as users(:manager)
    galaxy = products(:galaxy)
    patch admin_product_path(galaxy), params: { product: { variants_attributes: {
      "0" => { id: product_variants(:galaxy_128).id, price: 11_999, _destroy: "false" },
      "1712345678901" => { storage_gb: 256, color: "Білий", price: 14_999, stock: 1 } } } }
    assert_redirected_to edit_admin_product_path(galaxy)
    assert_equal [ 11_999, 14_999 ], galaxy.reload.variants.map(&:price)

    new_variant = galaxy.variants.last
    patch admin_product_path(galaxy), params: { product: { variants_attributes: {
      "0" => { id: new_variant.id, _destroy: "1" } } } }
    assert_not ProductVariant.exists?(new_variant.id)
  end

  test "телефон із замовленнями приховується, без замовлень — видаляється" do
    sign_in_as users(:manager)
    delete admin_product_path(products(:iphone))
    assert_not products(:iphone).reload.active?

    assert_difference -> { Product.count }, -1 do
      delete admin_product_path(products(:nokia))
    end
  end

  test "модерація відгуків і відповідь на звернення" do
    sign_in_as users(:manager)
    patch admin_review_path(reviews(:taras_galaxy)), params: { review: { approved: "1" } }
    assert reviews(:taras_galaxy).reload.approved?

    patch admin_feedback_message_path(feedback_messages(:question)),
          params: { feedback_message: { reply: "Так, підтримує." } }
    assert feedback_messages(:question).reload.answered?

    patch admin_feedback_message_path(feedback_messages(:question)),
          params: { feedback_message: { reply: "" } }
    assert_response :unprocessable_entity
  end

  test "менеджер додає категорію, бренд і будь-який товар без бренду" do
    sign_in_as users(:manager)
    [ admin_categories_path, new_admin_category_path, admin_brands_path, new_admin_brand_path ].each do |path|
      get path
      assert_response :success, path
    end

    post admin_categories_path, params: { category: { name: "Піца", position: 5 } }
    pizza = Category.find_by!(name: "Піца")
    assert_equal "pitsa", pizza.slug
    post admin_brands_path, params: { brand: { name: "Toyota", country: "Японія" } }
    assert Brand.exists?(name: "Toyota", slug: "toyota")

    post admin_products_path, params: { product: {
      name: "Піца Маргарита", category_id: pizza.id, brand_id: "", active: "1",
      extra_specs: "Склад: моцарела, томати\nВага: 550 г\nбез двокрапки",
      variants_attributes: { "0" => { color: "30 см", price: "219", stock: "20" },
                             "1" => { color: "40 см", price: "299", stock: "10" } } } }
    product = Product.find_by!(name: "Піца Маргарита")
    assert_nil product.brand
    assert_equal({ "Склад" => "моцарела, томати", "Вага" => "550 г" }, product.extra_specs_hash)
    assert_not product.specs.key?("NFC")

    get catalog_path(pizza)
    assert_select "h3", /Піца Маргарита/
    assert_select "legend", text: "Операційна система", count: 0
    get product_path(product)
    assert_response :success
    assert_select ".option-label", /Варіант/
    assert_select ".option-btn", text: /40 см/

    delete admin_category_path(pizza)
    assert Category.exists?(pizza.id), "категорію з товарами не можна видалити"
  end

  test "ролі змінює лише адміністратор, і не собі" do
    sign_in_as users(:manager)
    patch admin_user_path(users(:taras)), params: { user: { role: "admin" } }
    assert users(:taras).reload.customer?
    assert_equal "Дія доступна лише адміністратору.", flash[:alert]

    sign_in_as users(:admin)
    patch admin_user_path(users(:taras)), params: { user: { role: "manager" } }
    assert users(:taras).reload.manager?
    patch admin_user_path(users(:admin)), params: { user: { role: "customer" } }
    assert users(:admin).reload.admin?
  end
end
