# Звернення через форму зворотного зв'язку та відповідь
# менеджера (FR-6). Каркас: bin/rails g model FeedbackMessage …;
# теми, статуси, валідації та відповідь — власний код.
class FeedbackMessage < ApplicationRecord
  SUBJECTS = [ "Питання про товар", "Доставка та оплата",
               "Гарантія та повернення", "Робота сайту", "Інше" ].freeze
  STATUSES = { "pending" => "очікує відповіді",
               "answered" => "відповідь надано" }.freeze

  belongs_to :user, optional: true

  enum :status, { pending: 0, answered: 1 }

  normalizes :email, with: ->(e) { e.strip.downcase }

  validates :name, presence: true, length: { maximum: 60 }
  validates :email, presence: true,
                    format: { with: URI::MailTo::EMAIL_REGEXP, allow_blank: true }
  validates :subject, inclusion: { in: SUBJECTS }
  validates :body, presence: true, length: { minimum: 10, maximum: 2000 }
  validates :reply, presence: true, length: { maximum: 2000 }, if: :answered?

  scope :recent, -> { order(created_at: :desc) }

  # FR-6.3: відповідь менеджера бачить автор у «Моїх зверненнях»
  def answer!(text)
    update(reply: text, status: :answered, replied_at: Time.current)
  end

  def status_label = STATUSES[status]
end
