require "test_helper"

# Модульні тести користувача (FR-1, NFR-3) — власний код
class UserTest < ActiveSupport::TestCase
  def build_user(**attrs)
    User.new({ name: "Іван", email_address: " Ivan@Example.COM ", phone: "+380 (67) 000-11-22",
               password: "secret2026" }.merge(attrs))
  end

  test "email і телефон нормалізуються" do
    user = build_user
    assert user.valid?, user.errors.full_messages.to_sentence
    assert_equal "ivan@example.com", user.email_address
    assert_equal "+380670001122", user.phone
  end

  test "пароль: щонайменше 8 символів, літери й цифри" do
    assert build_user(password: "short1").invalid?
    user = build_user(password: "onlyletters")
    assert_not user.valid?
    assert_includes user.errors.full_messages, "Пароль має містити літери та цифри"
  end

  test "email унікальний" do
    user = build_user(email_address: "OLENA@phonehub.test")
    assert_not user.valid?
    assert user.errors.of_kind?(:email_address, :taken)
  end

  test "ролі та доступ до панелі" do
    assert users(:admin).staff?
    assert users(:manager).staff?
    assert_not users(:olena).staff?
    assert_equal "менеджер", users(:manager).role_label
    assert build_user(role: "superuser").invalid?
  end

  test "покупку враховано, поки замовлення не скасоване" do
    olena = users(:olena)
    assert olena.purchased?(products(:iphone))
    assert_not olena.purchased?(products(:galaxy))
    orders(:olena_completed).update_columns(status: Order.statuses[:cancelled])
    assert_not olena.purchased?(products(:iphone))
  end
end
