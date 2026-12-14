# Допоміжні методи каталогу та картки товару — власний код
# (порожній модуль згенеровано bin/rails g controller Products).
module ProductsHelper
  # Фото телефону потрібного розміру або заглушка-іконка
  def product_image(product, size = :thumb, photo: nil, **options)
    photo ||= product.photos.first
    return tag.div(tag.i(class: "bi bi-image"), class: "no-photo") unless photo
    image_tag photo.variant(size), alt: options.delete(:alt) || product.name,
                                   loading: "lazy", **options
  end

  # «від 31 999 грн», якщо ціна залежить від варіанта
  def price_label(product)
    min, max = product.price_range
    return "—" unless min
    min == max ? uah(min) : "від #{uah(min)}"
  end

  # «128 ГБ – 1 ТБ» або «256 ГБ»
  def storage_range(product)
    sizes = product.storages
    return if sizes.empty?
    [ sizes.first, sizes.last ].uniq.map { |gb| ProductVariant.storage_label(gb) }.join(" – ")
  end

  # Дані варіантів для Stimulus-контролера вибору пам'яті й кольору
  def variants_json(product)
    product.variants.map do |v|
      { id: v.id, storage: v.storage_gb, storageLabel: v.storage_label,
        color: v.color, hex: v.color_hex, price: uah(v.price),
        oldPrice: (uah(v.old_price) if v.discount?),
        discount: v.discount_percent, stock: v.stock }
    end.to_json
  end

  def stock_label(variant)
    case variant.stock
    when 0 then tag.span(class: "stock out") { tag.i(class: "bi bi-x-circle") + " Немає в наявності" }
    when 1..3 then tag.span(class: "stock low") { tag.i(class: "bi bi-exclamation-circle") + " Закінчується: #{variant.stock} шт." }
    else tag.span(class: "stock in") { tag.i(class: "bi bi-check-circle") + " Є в наявності" }
    end
  end

  # Значення фільтрів каталогу (FR-3.2)
  def filter_os = Product::OS.map { |os| [ os, os ] }
  def filter_ram
    Product.where.not(ram_gb: nil).distinct.order(:ram_gb).pluck(:ram_gb)
           .map { |gb| [ "#{gb} ГБ", gb.to_s ] }
  end
  def filter_storage
    ProductVariant.where.not(storage_gb: nil).distinct.order(:storage_gb)
                  .pluck(:storage_gb).map { |gb| [ ProductVariant.storage_label(gb), gb.to_s ] }
  end

  # Кольорові кружечки показуються, якщо варіанти мають різні кольори
  # (для піци «30 см» / «40 см» кольори однакові — лише назви)
  def swatches?(product) = product.variants.map(&:color_hex).compact.uniq.size > 1

  # Фільтри телефонів показуються, лише якщо в категорії є телефони
  def phone_filters?(category)
    scope = category ? Product.active.where(category:) : Product.active
    scope.where.not(os: nil).or(scope.where.not(ram_gb: nil)).exists?
  end

  # Бренди, що є в поточній категорії
  def filter_brands_for(category)
    scope = category ? Brand.where(id: Product.active.where(category:).select(:brand_id)) : Brand
    scope.ordered.map { |b| [ b.name, b.slug ] }
  end

  def compared?(product) = compare_ids.include?(product.id)
end
