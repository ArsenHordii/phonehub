# Модель товару каталогу PhoneHub (FR-2, FR-3): телефон або будь-який
# інший товар — характеристики телефону необов'язкові, а довільні
# характеристики задаються рядками «Назва: значення».
# Каркас: bin/rails g model Product …; зв'язки, фото, валідації,
# скоупи пошуку й фільтрів та методи — власний код.
class Product < ApplicationRecord
  OS = %w[iOS Android KaiOS Інша].freeze
  SORTS = { "popular" => "Спочатку популярні",
            "cheap" => "Спочатку дешевші",
            "expensive" => "Спочатку дорожчі",
            "new" => "Спочатку новинки" }.freeze
  PHOTO_TYPES = %w[image/jpeg image/png image/webp].freeze

  belongs_to :category
  belongs_to :brand, optional: true
  has_many :variants, -> { order(:storage_gb, :price, :id) },
           class_name: "ProductVariant", dependent: :destroy,
           inverse_of: :product
  has_many :reviews, dependent: :destroy
  has_many :approved_reviews, -> { where(approved: true).order(created_at: :desc) },
           class_name: "Review"
  has_many_attached :photos do |photo|
    photo.variant :thumb, resize_to_limit: [ 360, 360 ]
    photo.variant :large, resize_to_limit: [ 900, 900 ]
  end
  accepts_nested_attributes_for :variants, allow_destroy: true,
                                reject_if: :all_blank

  validates :name, presence: true, length: { maximum: 120 }
  validates :slug, presence: true, uniqueness: true,
                   format: { with: /\A[a-z0-9-]+\z/ }, if: -> { name.present? }
  validates :os, inclusion: { in: OS }, allow_blank: true
  validates :ram_gb, :main_camera_mp, :front_camera_mp, :battery_mah,
            :sim_count, numericality: { only_integer: true, greater_than: 0 },
            allow_nil: true
  validates :screen_size, numericality: { greater_than: 0, less_than: 10 },
                          allow_nil: true
  validates :release_year, numericality: { only_integer: true, in: 2000..2030 },
                           allow_nil: true
  validate :has_variants
  validate :unique_variants
  validate :photos_are_images
  validate :ordered_variants_kept

  before_validation :generate_slug
  before_save :cache_min_price

  scope :active, -> { where(active: true) }
  scope :search, lambda { |query|
    next all if query.blank?
    pattern = "%#{sanitize_sql_like(query.strip)}%"
    left_joins(:brand).where("products.name LIKE :q OR brands.name LIKE :q " \
                        "OR products.processor LIKE :q", q: pattern)
  }
  scope :with_brands, ->(slugs) { slugs.present? ? where(brand: Brand.where(slug: slugs)) : all }
  scope :with_os, ->(list) { list.present? ? where(os: list) : all }
  scope :with_ram, ->(list) { list.present? ? where(ram_gb: list) : all }
  scope :with_storage, lambda { |list|
    list.present? ? where(id: ProductVariant.where(storage_gb: list).select(:product_id)) : all
  }
  scope :with_nfc, ->(flag) { flag == "1" ? where(nfc: true) : all }
  scope :in_stock_only, lambda { |flag|
    flag == "1" ? where(id: ProductVariant.where("stock > 0").select(:product_id)) : all
  }
  scope :price_between, lambda { |from, to|
    scope = all
    scope = scope.where(min_price: from.to_d..) if from.present?
    scope = scope.where(min_price: ..to.to_d) if to.present?
    scope
  }
  scope :sorted, lambda { |key|
    case key
    when "cheap" then order(:min_price)
    when "expensive" then order(min_price: :desc)
    when "new" then order(release_year: :desc, created_at: :desc)
    else order(sales_count: :desc, name: :asc)
    end
  }

  def to_param = slug

  def rating
    marks = approved_reviews.map(&:rating)
    (marks.sum.to_f / marks.size).round(1) if marks.any?
  end

  def in_stock? = variants.any?(&:in_stock?)

  # Варіант, що показується першим: найдешевший з наявних
  def default_variant
    variants.select(&:in_stock?).min_by(&:price) || variants.min_by(&:price)
  end

  def storages = variants.filter_map(&:storage_gb).uniq.sort

  def colors = variants.map { |v| [ v.color, v.color_hex ] }.uniq

  def price_range = variants.map(&:price).minmax

  def discount? = variants.any?(&:discount?)

  # Чи купували цей товар (тоді його не можна видалити)
  def ordered? = OrderItem.joins(:product_variant)
                          .exists?(product_variants: { product_id: id })

  # Чи заповнено характеристики телефону (тоді показується й NFC)
  def phone_specs?
    [ os, screen_size, display_type, resolution, processor, ram_gb, main_camera_mp,
      front_camera_mp, battery_mah, sim_count ].any?(&:present?)
  end

  # Довільні характеристики: кожен рядок «Назва: значення»
  def extra_specs_hash
    extra_specs.to_s.lines.filter_map do |line|
      name, value = line.split(":", 2).map(&:strip)
      [ name, value ] if name.present? && value.present?
    end.to_h
  end

  # Характеристики для картки товару та порівняння (FR-3.3)
  def specs
    {
      "Бренд" => brand&.name,
      "Операційна система" => os,
      "Діагональ екрана" => screen_size && "#{screen_size.to_s.sub('.', ',')}″",
      "Тип екрана" => display_type,
      "Роздільна здатність" => resolution,
      "Процесор" => processor,
      "Оперативна пам'ять" => ram_gb && "#{ram_gb} ГБ",
      "Вбудована пам'ять" => storages.map { |s| ProductVariant.storage_label(s) }.join(" / ").presence,
      "Основна камера" => main_camera_mp && "#{main_camera_mp} Мп",
      "Фронтальна камера" => front_camera_mp && "#{front_camera_mp} Мп",
      "Акумулятор" => battery_mah && "#{battery_mah} мА·год",
      "Кількість SIM" => sim_count,
      "NFC" => (nfc? ? "так" : "ні" if phone_specs? || nfc?),
      "Рік випуску" => release_year
    }.compact.merge(extra_specs_hash)
  end

  private
    # Адреса сторінки з назви (з транслітерацією); за збігу — суфікс -2, -3…
    def generate_slug
      return if slug.present? || name.blank?
      base = name.parameterize(locale: :uk).presence || "product"
      self.slug = base
      suffix = 1
      while Product.where.not(id:).exists?(slug:)
        self.slug = "#{base}-#{suffix += 1}"
      end
    end

    def cache_min_price
      prices = variants.reject(&:marked_for_destruction?).map(&:price).compact
      self.min_price = prices.min || 0
    end

    def has_variants
      return if variants.reject(&:marked_for_destruction?).any?
      errors.add(:variants, :blank)
    end

    # Комбінація «пам'ять + колір» не повторюється в межах товару
    def unique_variants
      keys = variants.reject(&:marked_for_destruction?)
                     .map { |v| [ v.storage_gb, v.color.to_s.strip.downcase ] }
      errors.add(:variants, :duplicated) if keys.uniq.size < keys.size
    end

    # Варіант, що є в замовленнях, не видаляється (лише залишок 0)
    def ordered_variants_kept
      return unless variants.any? { |v| v.marked_for_destruction? && v.order_items.exists? }
      errors.add(:variants, :ordered)
    end

    # NFR: фото лише у форматах JPEG/PNG/WebP і не більші за 5 МБ
    def photos_are_images
      photos.each do |photo|
        next if PHOTO_TYPES.include?(photo.blob.content_type) &&
                photo.blob.byte_size <= 5.megabytes
        errors.add(:photos, :invalid_image)
      end
    end
end
