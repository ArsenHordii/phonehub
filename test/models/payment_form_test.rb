require "test_helper"

# Модульні тести демо-оплати карткою (FR-4.8, NFR-4) — власний код
class PaymentFormTest < ActiveSupport::TestCase
  setup do
    cart = Cart.create!.tap { |c| c.add(product_variants(:galaxy_128), 1) }
    @order = Order.place(cart, { full_name: "Олена Коваль", phone: "+380633334455",
                                 email: "olena@phonehub.test", delivery_method: "pickup",
                                 payment_method: "card", consent: "1" })
  end

  def card(**attrs)
    PaymentForm.new({ card_number: "4242 4242 4242 4242", expiry: "12/40",
                      cvv: "123", holder: "OLENA KOVAL" }.merge(attrs))
  end

  test "алгоритм Луна" do
    assert PaymentForm.luhn_valid?("4242424242424242")
    assert PaymentForm.luhn_valid?("5555555555554444")
    assert_not PaymentForm.luhn_valid?("4242424242424241")
  end

  test "платіжна система за першими цифрами" do
    assert_equal "Visa", card.brand
    assert_equal "Mastercard", card(card_number: "5555 5555 5555 4444").brand
  end

  test "неправильні номер, строк дії та CVV" do
    form = card(card_number: "1234 5678 9012 3456", expiry: "13/30", cvv: "12")
    assert_not form.charge(@order)
    assert form.errors.added?(:card_number, :invalid)
    assert form.errors.added?(:expiry, :invalid)
    assert form.errors.include?(:cvv)
    assert @order.reload.payment_pending?
  end

  test "прострочена картка" do
    form = card(expiry: "01/20")
    assert_not form.valid?
    assert form.errors.added?(:expiry, :expired)
  end

  test "банк відхиляє тестову картку" do
    form = card(card_number: "4000 0000 0000 0002")
    assert_not form.charge(@order)
    assert form.errors.added?(:base, :declined)
    assert @order.reload.payment_pending?
  end

  test "успішна оплата зберігає лише останні 4 цифри" do
    assert card.charge(@order)
    @order.reload
    assert @order.payment_paid?
    assert_equal "4242", @order.card_last4
    assert_equal "Visa", @order.card_brand
    assert_not @order.attributes.values.any? { _1.to_s.include?("4242424242424242") }
  end
end
