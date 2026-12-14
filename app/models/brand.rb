# Бренд (виробник) товару, необов'язковий (фільтр каталогу FR-3.2);
# менеджер створює бренди в панелі керування.
# Каркас: bin/rails g model Brand …; зв'язки, валідації
# та скоуп — власний код.
class Brand < ApplicationRecord
  has_many :products, dependent: :restrict_with_error

  validates :name, presence: true, uniqueness: true
  validates :slug, presence: true, uniqueness: true,
                   format: { with: /\A[a-z0-9-]+\z/ }

  before_validation :generate_slug

  scope :ordered, -> { order(:name) }

  def to_param = slug

  private
    # Адреса з назви (з транслітерацією), якщо її не задано
    def generate_slug
      return if slug.present? || name.blank?
      base = name.parameterize(locale: :uk).presence || "brand"
      self.slug = base
      suffix = 1
      while self.class.where.not(id:).exists?(slug:)
        self.slug = "#{base}-#{suffix += 1}"
      end
    end
end
