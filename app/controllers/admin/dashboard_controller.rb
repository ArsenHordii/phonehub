# Головна сторінка панелі: показники, нові замовлення,
# залишки (FR-7.1). Каркас: bin/rails g controller
# Admin::Dashboard index; дія — власний код.
class Admin::DashboardController < Admin::BaseController
  LOW_STOCK = 2

  def index
    paid = Order.where(payment_status: :paid)
    @stats = {
      orders_today: Order.where(created_at: Time.current.all_day).count,
      new_orders: Order.created.count,
      revenue_month: paid.where(paid_at: Time.current.all_month).sum(:total),
      pending_reviews: Review.pending.count,
      pending_messages: FeedbackMessage.pending.count
    }
    @recent_orders = Order.order(created_at: :desc).limit(6)
    @low_stock = ProductVariant.includes(:product).where(stock: ..LOW_STOCK)
                               .order(:stock).limit(8)
    @top_products = Product.order(sales_count: :desc).limit(5)
  end
end
