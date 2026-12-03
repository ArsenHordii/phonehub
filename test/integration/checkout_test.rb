require "test_helper"

# Інтеграційні тести кошика, оформлення й демо-оплати
# (FR-4, NFR-3, NFR-4) — власний код
class CheckoutTest < ActionDispatch::IntegrationTest
  test "гість оформлює замовлення з оплатою при отриманні" do
    add_to_cart product_variants(:galaxy_128), quantity: 2
    get cart_path
    assert_select "td, .cart-total, body", text: /25 998/

    assert_difference -> { Order.count } do
      post orders_path, params: { order: order_params }
    end
    order = Order.last
    assert_redirected_to order_path(order)
    assert_equal 8, product_variants(:galaxy_128).reload.stock
    assert_equal 0, order.delivery_cost # від 10 000 грн — безкоштовно

    follow_redirect!
    assert_select "h1", /#{order.number}/
  end

  test "чуже замовлення недоступне" do
    add_to_cart product_variants(:galaxy_128)
    post orders_path, params: { order: order_params }
    order = Order.last

    reset!
    get order_path(order)
    assert_response :not_found
    get order_path(orders(:olena_completed))
    assert_response :not_found
  end

  test "оформлення з порожнім кошиком повертає до кошика" do
    get new_order_path
    assert_redirected_to cart_path
  end

  test "помилки форми оформлення" do
    add_to_cart product_variants(:galaxy_128)
    assert_no_difference -> { Order.count } do
      post orders_path, params: { order: order_params(phone: "123", city: "", consent: "0") }
    end
    assert_response :unprocessable_entity
    assert_select ".invalid-feedback, .text-danger", minimum: 2
  end

  test "оплата карткою: відмова банку, потім успіх" do
    add_to_cart product_variants(:iphone_128)
    post orders_path, params: { order: order_params(payment_method: "card") }
    order = Order.last
    assert_redirected_to new_order_payment_path(order)

    card = { card_number: "4000 0000 0000 0002", expiry: "12/40", cvv: "123", holder: "DMYTRO SAVCHUK" }
    post order_payment_path(order), params: { payment: card }
    assert_response :unprocessable_entity
    assert_select "body", /Банк відхилив платіж/
    assert_select "input[name='payment[card_number]'][value]", count: 0

    post order_payment_path(order), params: { payment: card.merge(card_number: "4242 4242 4242 4242") }
    assert_redirected_to order_path(order)
    assert order.reload.payment_paid?
    assert_equal "4242", order.card_last4

    get new_order_payment_path(order)
    assert_redirected_to order_path(order)
  end

  test "номер картки не потрапляє в журнал" do
    filter = ActiveSupport::ParameterFilter.new(Rails.application.config.filter_parameters)
    filtered = filter.filter("payment" => { "card_number" => "4242424242424242", "cvv" => "123" })
    assert_equal "[FILTERED]", filtered["payment"]["card_number"]
    assert_equal "[FILTERED]", filtered["payment"]["cvv"]
  end

  test "зміна кількості та видалення позиції кошика" do
    add_to_cart product_variants(:galaxy_128)
    item = CartItem.last
    patch cart_item_path(item), params: { quantity: 3 }
    assert_equal 3, item.reload.quantity
    patch cart_item_path(item), params: { quantity: 0 }
    assert_not CartItem.exists?(item.id)
  end

  test "товар, якого немає в наявності, не додається" do
    product_variants(:nokia_black).update!(stock: 0)
    add_to_cart product_variants(:nokia_black)
    assert_match(/тимчасово немає в наявності/, flash[:alert])
  end
end
