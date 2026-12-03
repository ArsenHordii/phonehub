# Користувач. Згенеровано: bin/rails generate authentication;
# ролі, профіль, зв'язки та валідації — власний код (FR-1).
class User < ApplicationRecord
  ROLES = { "customer" => "покупець", "manager" => "менеджер",
            "admin" => "адміністратор" }.freeze

  has_secure_password
  # Поле форми зміни пароля в профілі (не зберігається в БД)
  attr_accessor :current_password
  has_many :sessions, dependent: :destroy
  has_one :cart, dependent: :destroy
  has_many :orders, -> { order(created_at: :desc) }, dependent: :nullify
  has_many :reviews, dependent: :destroy
  has_many :feedback_messages, -> { order(created_at: :desc) },
           dependent: :nullify

  enum :role, { customer: 0, manager: 1, admin: 2 }, validate: true

  normalizes :email_address, with: ->(e) { e.strip.downcase }
  normalizes :phone, with: ->(p) { p.gsub(/[^\d+]/, "") }

  validates :name, presence: true, length: { maximum: 60 }
  validates :email_address, presence: true, uniqueness: true,
                            format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :phone, presence: true,
                    format: { with: /\A\+?\d{10,13}\z/, allow_blank: true }
  # FR-1.3: щонайменше 8 символів, літери та цифри
  validates :password, length: { minimum: 8 },
                       format: { with: /\A(?=.*\p{L})(?=.*\d).*\z/m,
                                 message: :letters_and_digits },
                       allow_nil: true

  def staff? = manager? || admin?

  def role_label = ROLES[role]

  # FR-5.1: відгук — лише на придбаний і не скасований товар
  def purchased?(product)
    orders.where.not(status: :cancelled)
          .joins(items: :product_variant)
          .exists?(product_variants: { product_id: product.id })
  end
end
