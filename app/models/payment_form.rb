# Форма демо-оплати карткою (FR-4.8). Модель без таблиці:
# ActiveModel перевіряє номер за алгоритмом Луна, строк дії та
# CVV; повний номер і CVV ніде не зберігаються (NFR-4).
class PaymentForm
  include ActiveModel::Model
  include ActiveModel::Attributes

  # Тестова картка, яку «банк» відхиляє (сценарій відмови)
  DECLINED = %w[4000000000000002].freeze

  attribute :card_number, :string
  attribute :expiry, :string
  attribute :cvv, :string
  attribute :holder, :string

  validates :holder, presence: true,
                     format: { with: /\A[A-Za-z][A-Za-z' .-]{2,40}\z/,
                               allow_blank: true }
  validates :cvv, format: { with: /\A\d{3}\z/ }
  validate :card_number_valid
  validate :expiry_valid

  # Алгоритм Луна: кожна друга цифра справа подвоюється
  def self.luhn_valid?(number)
    sum = number.reverse.chars.each_with_index.sum do |ch, i|
      d = ch.to_i
      d *= 2 if i.odd?
      d > 9 ? d - 9 : d
    end
    (sum % 10).zero?
  end

  def digits = card_number.to_s.gsub(/\D/, "")

  def last4 = digits.last(4)

  def brand
    case digits
    when /\A4/ then "Visa"
    when /\A(5[1-5]|2[2-7])/ then "Mastercard"
    else "Картка"
    end
  end

  # Демо-шлюз: при успіху замовлення позначається оплаченим
  def charge(order)
    return false unless valid?
    if DECLINED.include?(digits)
      errors.add(:base, :declined)
      return false
    end
    order.pay!(self)
    true
  end

  private
    def card_number_valid
      unless digits.length.between?(13, 19) && self.class.luhn_valid?(digits)
        errors.add(:card_number, :invalid)
      end
    end

    def expiry_valid
      match = expiry.to_s.strip.match(%r{\A(\d{2})\s*/\s*(\d{2})\z})
      month = match && match[1].to_i
      unless month&.between?(1, 12)
        return errors.add(:expiry, :invalid)
      end
      last_day = Date.new(2000 + match[2].to_i, month, 1).end_of_month
      errors.add(:expiry, :expired) if last_day < Date.current
    end
end
