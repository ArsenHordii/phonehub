require "test_helper"

# Модульні тести замовлення: доставка, оформлення з резервуванням
# залишку, статуси, оплата (FR-4.5–FR-4.8, FR-7.2) — власний код
class OrderTest < ActiveSupport::TestCase
  ATTRS = { full_name: "Тарас Бойко", phone: "+38 (097) 444-55-66",
            email: " Taras@PhoneHub.test ", delivery_method: "nova_poshta",
            city: "Тернопіль", delivery_address: "Відділення № 1",
            payment_method: "cash", consent: "1" }.freeze

  def cart_with(variant, quantity = 1)
    Cart.create!.tap { |cart| cart.add(variant, quantity) }
  end

  test "вартість доставки й безкоштовна доставка від 10 000 грн" do
    assert_equal 90, Order.delivery_cost_for(:nova_poshta, 5_000)
    assert_equal 0, Order.delivery_cost_for(:nova_poshta, 10_000)
    assert_equal 150, Order.delivery_cost_for(:courier, 50_000)
    assert_equal 0, Order.delivery_cost_for(:pickup, 100)
  end

  test "оформлення: знімок ціни, резерв залишку, очищення кошика" do
    cart = cart_with(product_variants(:iphone_256), 2)
    order = Order.place(cart, ATTRS, user: users(:taras))

    assert order.persisted?, order.errors.full_messages.to_sentence
    assert_equal format("PH-%06d", order.id), order.number
    assert_equal "+380974445566", order.phone
    assert_equal "taras@phonehub.test", order.email
    assert_equal 73_998, order.items_total
    assert_equal 0, order.delivery_cost
    assert_equal "256 ГБ, Чорний", order.items.first.variant_label
    assert_equal 0, product_variants(:iphone_256).reload.stock
    assert_equal 12, products(:iphone).reload.sales_count
    assert cart.reload.empty?
  end

  test "оформлення не проходить, якщо товар закінчився" do
    cart = cart_with(product_variants(:nokia_black))
    product_variants(:nokia_black).update!(stock: 0)
    order = Order.place(cart, ATTRS)

    assert_not order.persisted?
    assert order.errors.added?(:base, :out_of_stock, name: "Nokia 105")
    assert_equal 1, cart.reload.items_count
  end

  test "адреса не потрібна для самовивозу, згода обов'язкова" do
    order = Order.place(cart_with(product_variants(:galaxy_128)),
                        ATTRS.merge(delivery_method: "pickup", city: "",
                                    delivery_address: "", consent: "0"))
    assert_not order.persisted?
    assert order.errors.added?(:consent, :accepted)
    assert_not order.errors.include?(:city)
  end

  test "порожній кошик не оформлюється" do
    order = Order.place(Cart.create!, ATTRS)
    assert order.errors.added?(:base, :empty_cart)
  end

  test "неоплачене онлайн-замовлення не можна підтвердити" do
    order = Order.place(cart_with(product_variants(:galaxy_128)),
                        ATTRS.merge(payment_method: "card"))
    assert_equal %w[cancelled], order.next_statuses
    assert_not order.change_status!(:confirmed, by: users(:manager))
    assert order.created?
  end

  test "життєвий цикл замовлення з оплатою при отриманні" do
    order = Order.place(cart_with(product_variants(:galaxy_128)), ATTRS)
    assert_not order.change_status!(:completed, by: users(:manager))
    %w[confirmed shipped completed].each do |status|
      assert order.change_status!(status, by: users(:manager))
    end
    assert order.payment_paid?
    assert_equal 3, order.status_changes.count
    assert_equal users(:manager), order.status_changes.last.user
  end

  test "скасування повертає залишок і кошти" do
    order = Order.place(cart_with(product_variants(:galaxy_128), 2),
                        ATTRS.merge(payment_method: "card"))
    PaymentForm.new(card_number: "4242 4242 4242 4242", expiry: "12/40",
                    cvv: "123", holder: "TARAS BOIKO").charge(order)
    assert_equal 8, product_variants(:galaxy_128).reload.stock

    assert order.change_status!(:cancelled, by: users(:taras))
    assert order.payment_refunded?
    assert_equal 10, product_variants(:galaxy_128).reload.stock
    assert_equal 20, products(:galaxy).reload.sales_count
  end
end
