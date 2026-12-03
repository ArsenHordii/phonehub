# Оформлення замовлення, перегляд та історія замовлень,
# скасування покупцем (FR-4.5–FR-4.7, FR-1.5).
# Каркас: bin/rails g controller Orders index show new;
# дії та перевірка доступу (NFR-3) — власний код.
class OrdersController < ApplicationController
  allow_unauthenticated_access only: %i[show new create]
  before_action :require_items, only: %i[new create]

  def index
    @orders = Current.user.orders.includes(:items)
  end

  def show
    @order = visible_orders
      .includes(status_changes: :user,
                items: { product_variant: { product: { photos_attachments: :blob } } })
      .find(params[:id])
  end

  def new
    user = Current.user
    last = user&.orders&.first
    @order = Order.new(full_name: user&.name, phone: user&.phone,
                       email: user&.email_address, payment_method: "card",
                       delivery_method: last&.delivery_method || "nova_poshta",
                       city: last&.city, delivery_address: last&.delivery_address)
  end

  def create
    @order = Order.place(current_cart, order_params, user: Current.user)
    if @order.persisted?
      session[:order_ids] = [ *session[:order_ids], @order.id ].last(10)
      if @order.payment_card?
        redirect_to new_order_payment_path(@order),
                    notice: "Замовлення #{@order.number} оформлено. Залишилося оплатити його карткою."
      else
        redirect_to @order, notice: "Дякуємо! Замовлення #{@order.number} прийнято. " \
                                    "Менеджер зв'яжеться з вами для підтвердження."
      end
    else
      render :new, status: :unprocessable_entity
    end
  end

  # Покупець може скасувати лише нове замовлення
  def cancel
    @order = Current.user.orders.find(params[:id])
    if @order.cancellable_by_customer? && @order.change_status!(:cancelled, by: Current.user)
      message = "Замовлення #{@order.number} скасовано."
      message += " Кошти повернуться на картку протягом 3 робочих днів." if @order.payment_refunded?
      redirect_to @order, notice: message
    else
      redirect_to @order, alert: "Замовлення вже в роботі. Щоб скасувати його, зверніться до менеджера."
    end
  end

  private
    def order_params
      params.expect(order: %i[full_name phone email delivery_method city
                              delivery_address payment_method comment consent])
    end

    def require_items
      redirect_to cart_path, alert: "Кошик порожній." if current_cart.empty?
    end
end
