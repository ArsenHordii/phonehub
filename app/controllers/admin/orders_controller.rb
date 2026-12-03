# Обробка замовлень менеджером: фільтри, перегляд, зміна
# статусу з історією (FR-7.2). Каркас: bin/rails g controller
# Admin::Orders index show; дії — власний код.
class Admin::OrdersController < Admin::BaseController
  def index
    @orders = Order.includes(:user, :items).order(created_at: :desc)
    @orders = @orders.where(status: params[:status]) if Order.statuses.key?(params[:status])
    @orders = @orders.where(payment_status: params[:payment]) if Order.payment_statuses.key?(params[:payment])
    if params[:q].present?
      q = "%#{Order.sanitize_sql_like(params[:q].strip)}%"
      @orders = @orders.where("number LIKE :q OR full_name LIKE :q OR phone LIKE :q", q:)
    end
  end

  def show
    @order = Order.includes(status_changes: :user, items: { product_variant: :product })
                  .find(params[:id])
  end

  def update
    @order = Order.find(params[:id])
    status = params.expect(order: [ :status ])[:status]
    if @order.change_status!(status, by: Current.user)
      redirect_to admin_order_path(@order), notice: "Статус змінено: «#{@order.status_label}»."
    else
      redirect_to admin_order_path(@order), alert: "Такий перехід статусу неможливий."
    end
  end
end
