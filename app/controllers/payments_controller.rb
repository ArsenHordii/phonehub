# Демо-оплата замовлення карткою (FR-4.8, NFR-4).
# Каркас: bin/rails g controller Payments new; дії, обмеження
# частоти спроб і перевірка доступу — власний код.
class PaymentsController < ApplicationController
  allow_unauthenticated_access
  before_action :set_order
  rate_limit to: 10, within: 5.minutes, only: :create,
             with: -> { redirect_to new_order_payment_path(params[:order_id]),
                                    alert: "Забагато спроб оплати. Спробуйте через кілька хвилин." }

  def new
    @payment = PaymentForm.new
  end

  def create
    @payment = PaymentForm.new(payment_params)
    if @payment.charge(@order)
      redirect_to @order, notice: "Оплату #{helpers.uah(@order.total)} карткою " \
                                  "#{@payment.brand} •••• #{@payment.last4} проведено успішно."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private
    def set_order
      @order = visible_orders.find(params[:order_id])
      redirect_to @order, notice: "Замовлення не потребує оплати." unless @order.awaiting_payment?
    end

    def payment_params
      params.expect(payment: %i[card_number expiry cvv holder])
    end
end
