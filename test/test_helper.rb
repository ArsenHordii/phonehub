ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all

    # Пароль усіх тестових користувачів із test/fixtures/users.yml — власний код
    TEST_PASSWORD = "Testpass2026"
  end
end

# Хелпери інтеграційних тестів — власний код
class ActionDispatch::IntegrationTest
  def sign_in_as(user)
    post session_path, params: { email_address: user.email_address,
                                 password: TEST_PASSWORD }
    assert_response :redirect
  end

  # Кладе варіант у кошик поточного відвідувача
  def add_to_cart(variant, quantity: 1)
    post cart_items_path, params: { product_variant_id: variant.id, quantity: }
  end

  def order_params(**overrides)
    { full_name: "Дмитро Савчук", phone: "+380935556677",
      email: "dmytro@example.com", delivery_method: "nova_poshta",
      city: "Одеса", delivery_address: "Відділення № 12",
      payment_method: "cash", consent: "1" }.merge(overrides)
  end
end
