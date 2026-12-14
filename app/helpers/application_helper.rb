# Допоміжні методи представлень — власний код
# (порожній модуль згенеровано командою rails new).
module ApplicationHelper
  CATEGORY_ICONS = { "smartphones" => "bi-phone",
                     "foldables" => "bi-phone-flip",
                     "feature-phones" => "bi-telephone" }.freeze
  STATUS_COLORS = { "created" => "primary", "confirmed" => "info",
                    "shipped" => "warning", "completed" => "success",
                    "cancelled" => "secondary" }.freeze
  PAYMENT_COLORS = { "pending" => "warning", "paid" => "success",
                     "refunded" => "secondary" }.freeze

  # Сума у гривнях: «31 999 грн»
  def uah(amount)
    number_to_currency(amount, unit: "грн", format: "%n %u",
                       precision: 0, delimiter: " ")
  end

  def stars(rating)
    full = rating.to_f.round
    tag.span("★" * full + "☆" * (5 - full), class: "stars",
             title: rating ? "Оцінка #{decimal(rating)} з 5" : "Ще немає оцінок")
  end

  # Десяткова кома: 4,5
  def decimal(number) = number.to_s.sub(".", ",")

  # Значення для числового поля форми: 33999 замість «33999.0»
  def plain_number(value)
    return if value.nil?
    value.to_d.frac.zero? ? value.to_i : value.to_d.to_s("F")
  end

  # Українські форми множини: 1 відгук, 2 відгуки, 5 відгуків
  def plural(count, one, few, many)
    word = if (11..14).cover?(count % 100) then many
    elsif count % 10 == 1 then one
    elsif (2..4).cover?(count % 10) then few
    else many
    end
    "#{count} #{word}"
  end

  def nav_link(name, path)
    tag.li(class: "nav-item") do
      link_to name, path, class: [ "nav-link", { active: current_page?(path) } ],
                          "aria-current": ("page" if current_page?(path))
    end
  end

  # Повідомлення про помилку поряд із полем
  def field_error(record, attribute)
    return unless record.errors.include?(attribute)
    tag.div(record.errors.full_messages_for(attribute).first,
            class: "invalid-feedback d-block")
  end

  def invalid_class(record, attribute)
    "is-invalid" if record.errors.include?(attribute)
  end

  def status_badge(order)
    tag.span(order.status_label,
             class: "badge text-bg-#{STATUS_COLORS[order.status]}")
  end

  def payment_badge(order)
    tag.span(order.payment_status_label,
             class: "badge text-bg-#{PAYMENT_COLORS[order.payment_status]}")
  end

  def category_icon(category)
    tag.i(class: [ "bi", CATEGORY_ICONS.fetch(category.slug, "bi-box-seam") ])
  end
end
