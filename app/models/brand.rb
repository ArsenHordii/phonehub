# Бренд виробника телефонів (фільтр каталогу FR-3.2).
# Каркас: bin/rails g model Brand …; зв'язки, валідації
# та скоуп — власний код.
class Brand < ApplicationRecord
  has_many :products, dependent: :restrict_with_error

  validates :name, presence: true, uniqueness: true
  validates :slug, presence: true, uniqueness: true,
                   format: { with: /\A[a-z0-9-]+\z/ }

  scope :ordered, -> { order(:name) }

  def to_param = slug
end
