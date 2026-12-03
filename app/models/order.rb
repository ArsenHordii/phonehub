# Замовлення. Каркас: bin/rails g model Order …; перелічення,
# розрахунок доставки, оформлення з кошика з резервуванням
# залишку (FR-4.5–FR-4.8), оплата та зміна статусу (FR-7.2) —
# власний код.
class Order < ApplicationRecord
  class OutOfStock < StandardError; end

  STATUSES = { "created" => "нове", "confirmed" => "підтверджене",
               "shipped" => "відправлене", "completed" => "виконане",
               "cancelled" => "скасоване" }.freeze
  # Дозволені переходи життєвого циклу замовлення
  TRANSITIONS = { "created" => %w[confirmed cancelled],
                  "confirmed" => %w[shipped cancelled],
                  "shipped" => %w[completed cancelled],
                  "completed" => [], "cancelled" => [] }.freeze
  DELIVERY = {
    "pickup" => { label: "Самовивіз із магазину", cost: 0 },
    "nova_poshta" => { label: "«Нова пошта», відділення", cost: 90 },
    "ukrposhta" => { label: "«Укрпошта», відділення", cost: 60 },
    "courier" => { label: "Кур'єр за адресою", cost: 150 }
  }.freeze
  FREE_DELIVERY_FROM = 10_000 # грн, крім кур'єрської доставки
  PAYMENT = { "card" => "Карткою онлайн",
              "cash" => "Готівкою або карткою при отриманні" }.freeze
  PAYMENT_STATUSES = { "pending" => "очікує оплати", "paid" => "оплачено",
                       "refunded" => "кошти повернуто" }.freeze

  belongs_to :user, optional: true
  has_many :items, class_name: "OrderItem", dependent: :destroy
  has_many :status_changes, -> { order(:created_at) },
           class_name: "OrderStatusChange", dependent: :destroy

  enum :status, { created: 0, confirmed: 1, shipped: 2,
                  completed: 3, cancelled: 4 }
  enum :delivery_method, { pickup: 0, nova_poshta: 1, ukrposhta: 2,
                           courier: 3 }, prefix: :delivery
  enum :payment_method, { cash: 0, card: 1 }, prefix: :payment
  enum :payment_status, { pending: 0, paid: 1, refunded: 2 },
       prefix: :payment

  normalizes :phone, with: ->(p) { p.gsub(/[^\d+]/, "") }
  normalizes :email, with: ->(e) { e.strip.downcase }

  validates :full_name, presence: true, length: { maximum: 80 }
  validates :phone, presence: true,
                    format: { with: /\A\+?\d{10,13}\z/, allow_blank: true }
  validates :email, presence: true,
                    format: { with: URI::MailTo::EMAIL_REGEXP, allow_blank: true }
  validates :city, :delivery_address, presence: true,
                                      unless: :delivery_pickup?
  validates :comment, length: { maximum: 500 }
  validates :consent, acceptance: true, on: :create
  validate :has_items, on: :create
  validate :items_in_stock, on: :create

  before_validation :calculate_totals, on: :create
  after_create { update_column(:number, format("PH-%06d", id)) }

  def self.delivery_cost_for(method, items_total)
    method = method.to_s
    return 0 if method != "courier" && items_total >= FREE_DELIVERY_FROM
    DELIVERY.dig(method, :cost) || 0
  end

  # FR-4.5–FR-4.7: замовлення з кошика у транзакції — знімок
  # назви й ціни, резервування залишку, очищення кошика
  def self.place(cart, attributes, user: nil)
    order = new(attributes.merge(user:))
    cart.items.includes(product_variant: :product).each do |ci|
      variant = ci.product_variant
      order.items.build(product_variant: variant,
                        product_name: variant.product.name,
                        variant_label: variant.label,
                        unit_price: variant.price, quantity: ci.quantity)
    end
    transaction do
      raise ActiveRecord::Rollback unless order.save
      order.send(:reserve_stock!)
      cart.items.destroy_all
    end
    order
  rescue OutOfStock => e
    order.errors.add(:base, :out_of_stock, name: e.message)
    order
  end

  # Наступні статуси, доступні менеджеру; неоплачене онлайн
  # замовлення не підтверджується
  def next_statuses
    list = TRANSITIONS[status]
    list -= [ "confirmed" ] if payment_card? && !payment_paid?
    list
  end

  # FR-7.2: кожна зміна фіксується з автором і часом
  def change_status!(new_status, by:)
    new_status = new_status.to_s
    return false unless next_statuses.include?(new_status)
    transaction do
      status_changes.create!(user: by, from_status: status,
                             to_status: new_status)
      attrs = { status: new_status }
      if new_status == "cancelled"
        return_stock!
        attrs[:payment_status] = :refunded if payment_paid?
      elsif new_status == "completed" && payment_cash?
        attrs.merge!(payment_status: :paid, paid_at: Time.current)
      end
      update!(attrs)
    end
    true
  end

  # FR-4.8: успішна демо-оплата — зберігаються лише останні
  # 4 цифри та платіжна система
  def pay!(card)
    update!(payment_status: :paid, paid_at: Time.current,
            card_last4: card.last4, card_brand: card.brand)
  end

  def awaiting_payment? = payment_card? && payment_pending? && !cancelled?

  def cancellable_by_customer? = created?

  def status_label = STATUSES[status]
  def delivery_label = DELIVERY.dig(delivery_method, :label)
  def payment_label = PAYMENT[payment_method]
  def payment_status_label = PAYMENT_STATUSES[payment_status]

  def items_count = items.sum(&:quantity)

  private
    def calculate_totals
      self.items_total = items.sum(&:subtotal)
      self.delivery_cost = self.class.delivery_cost_for(delivery_method,
                                                        items_total)
      self.total = items_total + delivery_cost
    end

    def has_items
      errors.add(:base, :empty_cart) if items.empty?
    end

    def items_in_stock
      items.each do |item|
        next if item.quantity <= item.product_variant.stock
        errors.add(:base, :out_of_stock, name: item.product_name)
      end
    end

    # Атомарне зменшення залишку: UPDATE … WHERE stock >= qty
    def reserve_stock!
      items.each do |item|
        updated = ProductVariant.where(id: item.product_variant_id)
                                .where("stock >= ?", item.quantity)
                                .update_all([ "stock = stock - ?", item.quantity ])
        raise OutOfStock, item.product_name if updated.zero?
        Product.update_counters(item.product_variant.product_id,
                                sales_count: item.quantity)
      end
    end

    def return_stock!
      items.each do |item|
        ProductVariant.update_counters(item.product_variant_id,
                                       stock: item.quantity)
        Product.update_counters(item.product_variant.product_id,
                                sales_count: -item.quantity)
      end
    end
end
