# Історія змін статусу замовлення (FR-7.2).
# Каркас: bin/rails g model OrderStatusChange …; методи — власні.
class OrderStatusChange < ApplicationRecord
  belongs_to :order
  belongs_to :user

  def from_label = Order::STATUSES[from_status]
  def to_label = Order::STATUSES[to_status]
end
