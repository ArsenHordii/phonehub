# Категорія каталогу (смартфони, аксесуари або будь-які інші товари);
# менеджер створює категорії в панелі керування.
# Каркас: bin/rails g model Category …; зв'язки, валідації
# та скоуп — власний код.
class Category < ApplicationRecord
  has_many :products, dependent: :restrict_with_error

  validates :name, presence: true, length: { maximum: 60 }
  validates :slug, presence: true, uniqueness: true,
                   format: { with: /\A[a-z0-9-]+\z/ }

  before_validation :generate_slug

  scope :ordered, -> { order(:position, :name) }

  def to_param = slug

  private
    # Адреса з назви (з транслітерацією), якщо її не задано
    def generate_slug
      return if slug.present? || name.blank?
      base = name.parameterize(locale: :uk).presence || "category"
      self.slug = base
      suffix = 1
      while self.class.where.not(id:).exists?(slug:)
        self.slug = "#{base}-#{suffix += 1}"
      end
    end
end
