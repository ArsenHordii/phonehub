# Категорія каталогу (смартфони, кнопкові телефони, аксесуари).
# Каркас: bin/rails g model Category …; зв'язки, валідації
# та скоуп — власний код.
class Category < ApplicationRecord
  has_many :products, dependent: :restrict_with_error

  validates :name, presence: true, length: { maximum: 60 }
  validates :slug, presence: true, uniqueness: true,
                   format: { with: /\A[a-z0-9-]+\z/ }

  scope :ordered, -> { order(:position, :name) }

  def to_param = slug
end
