# Поточний кошик гостя (за сесією) або покупця — власний код.
module CurrentCart
  extend ActiveSupport::Concern

  included do
    helper_method :current_cart
  end

  private
    def current_cart
      @current_cart ||= find_cart || Cart.new(user: Current.user)
    end

    # Кошик зберігається в БД лише під час першого додавання
    def current_cart!
      current_cart.tap do |cart|
        next if cart.persisted?
        cart.save!
        session[:cart_id] = cart.id unless Current.user
      end
    end

    def find_cart
      return Current.user.cart if Current.user
      Cart.find_by(id: session[:cart_id], user_id: nil)
    end

    # FR-4.4: після входу гостьовий кошик переходить до покупця
    def merge_guest_cart_into(user)
      guest = Cart.find_by(id: session.delete(:cart_id), user_id: nil)
      return unless guest
      (user.cart || user.create_cart!).merge!(guest)
    end
end
