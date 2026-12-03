require "test_helper"

# Інтеграційні тести облікових записів, особистого кабінету,
# відгуків і зворотного зв'язку (FR-1, FR-5, FR-6) — власний код
class AccountsTest < ActionDispatch::IntegrationTest
  test "реєстрація покупця" do
    assert_difference -> { User.count } do
      post registration_path, params: { user: {
        name: "Іван Петренко", email_address: "ivan@example.com", phone: "+380671234567",
        password: "secret2026", password_confirmation: "secret2026" } }
    end
    assert User.last.customer?
    follow_redirect!
    assert_select "header", /Іван/
  end

  test "неправильний пароль" do
    post session_path, params: { email_address: "olena@phonehub.test", password: "wrong" }
    assert_redirected_to new_session_path
    assert_equal "Неправильний email або пароль.", flash[:alert]
  end

  test "кошик гостя переходить до облікового запису після входу" do
    add_to_cart product_variants(:galaxy_128)
    sign_in_as users(:taras)
    assert_equal 1, users(:taras).reload.cart.items_count
  end

  test "історія замовлень лише для авторизованих" do
    get orders_path
    assert_redirected_to new_session_path

    sign_in_as users(:olena)
    get orders_path
    assert_select "a", text: "PH-000001"
  end

  test "покупець скасовує нове замовлення, залишок повертається" do
    sign_in_as users(:taras)
    add_to_cart product_variants(:galaxy_128)
    post orders_path, params: { order: order_params }
    order = users(:taras).orders.first

    patch cancel_order_path(order)
    assert order.reload.cancelled?
    assert_equal 10, product_variants(:galaxy_128).reload.stock

    patch cancel_order_path(orders(:olena_completed))
    assert_response :not_found
  end

  test "зміна пароля вимагає поточного пароля" do
    sign_in_as users(:olena)
    patch profile_path, params: { user: { name: "Олена", password: "newpass2026",
                                          password_confirmation: "newpass2026",
                                          current_password: "wrong" } }
    assert_response :unprocessable_entity
    assert users(:olena).reload.authenticate(TEST_PASSWORD)

    patch profile_path, params: { user: { name: "Олена", password: "newpass2026",
                                          password_confirmation: "newpass2026",
                                          current_password: TEST_PASSWORD } }
    assert_redirected_to edit_profile_path
    assert users(:olena).reload.authenticate("newpass2026")
  end

  test "відгук покупця з'являється після модерації" do
    reviews(:olena_iphone).destroy
    sign_in_as users(:olena)
    post product_reviews_path(products(:iphone)),
         params: { review: { rating: 4, body: "Добре тримає заряд цілий день." } }
    assert_redirected_to product_path(products(:iphone), tab: "reviews")
    assert_match(/після перевірки/, flash[:notice])

    get reviews_path
    assert_select "body", text: /Добре тримає заряд/, count: 0
    get product_path(products(:iphone), tab: "reviews")
    assert_select "#reviews", text: /з'явиться після перевірки/

    Review.last.update!(approved: true)
    get product_path(products(:iphone), tab: "reviews")
    assert_select "#reviews", text: /Ваш відгук опубліковано/
  end

  test "відгук на непридбаний телефон відхиляється" do
    sign_in_as users(:olena)
    assert_no_difference -> { Review.count } do
      post product_reviews_path(products(:galaxy)),
           params: { review: { rating: 5, body: "Не купувала, але подобається." } }
    end
    assert_match(/лише на придбаний телефон/, flash[:alert])
  end

  test "звернення гостя і користувача" do
    message = { name: "Андрій", email: "andrii@example.com", subject: "Робота сайту",
                body: "Не відкривається сторінка порівняння на телефоні." }
    post feedback_messages_path, params: { feedback_message: message }
    assert_redirected_to contacts_path

    sign_in_as users(:taras)
    post feedback_messages_path, params: { feedback_message: message.merge(name: "Тарас") }
    assert_redirected_to feedback_messages_path
    follow_redirect!
    assert_select "body", /Не відкривається сторінка порівняння/
  end
end
