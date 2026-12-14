# Варіант товару: обсяг пам'яті (для телефонів) і колір або інша
# назва варіанта («30 см», «Base») зі своєю ціною та залишком (FR-2.2, FR-3.4).
# Каркас: bin/rails g model ProductVariant …; валідації та
# методи — власний код.
class ProductVariant < ApplicationRecord
  STORAGES = [ 4, 8, 32, 64, 128, 256, 512, 1024 ].freeze

  belongs_to :product, inverse_of: :variants
  has_many :cart_items, dependent: :destroy
  has_many :order_items, dependent: :restrict_with_error

  validates :color, presence: true, length: { maximum: 40 }
  validates :color_hex, format: { with: /\A#\h{6}\z/ }, allow_blank: true
  validates :storage_gb, inclusion: { in: STORAGES }, allow_nil: true
  validates :price, presence: true, numericality: { greater_than: 0, allow_nil: true }
  validates :old_price, comparison: { greater_than: :price, message: :above_price },
                        allow_nil: true, if: :price
  validates :stock, numericality: { only_integer: true,
                                    greater_than_or_equal_to: 0 }
  validates :sku, presence: true, uniqueness: true

  before_validation :generate_sku

  def self.storage_label(gb)
    return if gb.nil?
    gb >= 1024 ? "#{gb / 1024} ТБ" : "#{gb} ГБ"
  end

  def storage_label = self.class.storage_label(storage_gb)

  # «256 ГБ, синій»
  def label = [ storage_label, color ].compact.join(", ")

  def full_name = "#{product.name} #{label}"

  def in_stock? = stock.to_i.positive?

  def discount? = old_price.present? && old_price > price

  def discount_percent
    ((1 - price / old_price) * 100).round if discount?
  end

  private
    def generate_sku
      self.sku = "PH-#{SecureRandom.alphanumeric(8).upcase}" if sku.blank?
    end
end
