# Демонстраційні дані PhoneHub — власний код.
# Каталог читається з db/seeds/phones.yml, фото — з db/seeds/images
# (Wikimedia Commons, автори й ліцензії у credits.yml).
#
# Облікові записи: admin@phonehub.test (адміністратор),
# manager@phonehub.test (менеджер), olena@phonehub.test і
# taras@phonehub.test (покупці). Пароль у розробці — phonehub2026;
# у продакшені — зі змінної середовища SEED_PASSWORD (або випадковий).
require "yaml"

PASSWORD = if Rails.env.production?
  ENV.fetch("SEED_PASSWORD") { SecureRandom.base58(16) }
else
  "phonehub2026"
end
SEEDS = Rails.root.join("db/seeds")

Product.find_each { |p| p.photos.purge }
[ OrderStatusChange, OrderItem, Order, CartItem, Cart, Review,
  FeedbackMessage, ProductVariant, Product, Brand, Category,
  Session, User ].each(&:delete_all)

# ---- Каталог ----
data = YAML.load_file(SEEDS.join("phones.yml"))
credits = YAML.load_file(SEEDS.join("images/credits.yml"))

categories = data["categories"].to_h { |c| [ c["slug"], Category.create!(c) ] }
brands = data["brands"].to_h { |b| [ b["slug"], Brand.create!(b) ] }

data["products"].each do |attrs|
  photos = attrs.delete("photos")
  product = Product.new(attrs.except("variants").merge(
    "category" => categories.fetch(attrs["category"]),
    "brand" => brands.fetch(attrs["brand"]),
    "variants_attributes" => attrs["variants"]))
  photos.each do |file|
    product.photos.attach(io: File.open(SEEDS.join("images", file)),
                          filename: file, content_type: "image/jpeg")
  end
  product.photo_credit = photos.map { |f| credits.fetch(f) }
                               .map { |c| "#{c['author']} (#{c['license']})" }
                               .uniq.join("; ")
  product.save!
end

# ---- Користувачі ----
admin = User.create!(name: "Адміністратор PhoneHub", role: :admin,
                     email_address: "admin@phonehub.test",
                     phone: "+380671112233", password: PASSWORD)
manager = User.create!(name: "Ірина Мельник", role: :manager,
                       email_address: "manager@phonehub.test",
                       phone: "+380502223344", password: PASSWORD)
olena = User.create!(name: "Олена Коваль", email_address: "olena@phonehub.test",
                     phone: "+380633334455", password: PASSWORD)
taras = User.create!(name: "Тарас Бойко", email_address: "taras@phonehub.test",
                     phone: "+380974445566", password: PASSWORD)

# ---- Замовлення (через ту саму логіку, що й на сайті) ----
def variant(name, storage: nil, color: nil)
  scope = Product.find_by!(name:).variants
  scope = scope.where(storage_gb: storage) if storage
  scope = scope.where(color:) if color
  scope.first!
end

def demo_order(user, lines, days_ago:, **attrs)
  cart = Cart.create!(user:)
  lines.each { |v, qty| cart.add(v, qty) }
  contact = user ? { full_name: user.name, phone: user.phone,
                     email: user.email_address } : {}
  order = Order.place(cart, contact.merge(attrs, consent: "1"), user:)
  raise order.errors.full_messages.to_sentence unless order.persisted?
  cart.destroy!
  order.update_columns(created_at: days_ago.days.ago)
  order
end

def pay(order, holder)
  PaymentForm.new(card_number: "4242 4242 4242 4242", expiry: "12/29",
                  cvv: "123", holder:).charge(order) or raise "payment failed"
end

o1 = demo_order(olena, [ [ variant("Apple iPhone 15", storage: 128, color: "Рожевий"), 1 ],
                         [ variant("Nokia 105 (2019)", color: "Чорний"), 1 ] ],
                days_ago: 12, delivery_method: :nova_poshta, city: "Київ",
                delivery_address: "Відділення № 25", payment_method: :card)
pay(o1, "OLENA KOVAL")
%w[confirmed shipped completed].each { |s| o1.change_status!(s, by: manager) }

o2 = demo_order(taras, [ [ variant("Xiaomi Redmi Note 14 Pro+ 5G", color: "Чорний"), 1 ],
                         [ variant("Google Pixel 7a", color: "Графітовий"), 1 ] ],
                days_ago: 9, delivery_method: :pickup, payment_method: :cash)
%w[confirmed shipped completed].each { |s| o2.change_status!(s, by: manager) }

o3 = demo_order(olena, [ [ variant("Samsung Galaxy A54 5G", color: "Білий"), 1 ] ],
                days_ago: 3, delivery_method: :courier, city: "Івано-Франківськ",
                delivery_address: "вул. Незалежності, 10, кв. 5",
                payment_method: :cash, comment: "Зателефонуйте за годину до приїзду")
o3.change_status!(:confirmed, by: manager)

o4 = demo_order(olena, [ [ variant("Xiaomi 14", color: "Чорний"), 1 ] ],
                days_ago: 2, delivery_method: :nova_poshta, city: "Львів",
                delivery_address: "Відділення № 3", payment_method: :cash)
o4.change_status!(:cancelled, by: olena)

o5 = demo_order(nil, [ [ variant("Samsung Galaxy S24 Ultra", storage: 256, color: "Сірий титан"), 1 ] ],
                days_ago: 1, full_name: "Дмитро Савчук", phone: "+380935556677",
                email: "dmytro@example.com", delivery_method: :nova_poshta,
                city: "Одеса", delivery_address: "Відділення № 12", payment_method: :card)
pay(o5, "DMYTRO SAVCHUK")

demo_order(taras, [ [ variant("Nokia 3310 (2017)", color: "Червоний"), 2 ] ],
           days_ago: 0, delivery_method: :ukrposhta, city: "Тернопіль",
           delivery_address: "Відділення 46001", payment_method: :card)

# ---- Відгуки (лише на придбані телефони) ----
[ [ olena, "Apple iPhone 15", 5, true,
    "Дуже задоволена: камера чудова, USB-C нарешті зручний. Доставили за два дні." ],
  [ olena, "Nokia 105 (2019)", 4, true,
    "Купила батькам як запасний телефон. Тримає заряд тиждень, кнопки великі." ],
  [ taras, "Xiaomi Redmi Note 14 Pro+ 5G", 5, true,
    "За свої гроші найкращий варіант. Заряджається дуже швидко, екран яскравий." ],
  [ taras, "Google Pixel 7a", 4, false,
    "Фото відмінні, але корпус трохи нагрівається під час зйомки відео." ] ]
  .each do |user, name, rating, approved, body|
    Review.create!(user:, product: Product.find_by!(name:), rating:, approved:, body:)
  end

# ---- Звернення через форму зворотного зв'язку ----
FeedbackMessage.create!(user: olena, name: olena.name, email: olena.email_address,
                        subject: "Доставка та оплата",
                        body: "Чи можна оплатити замовлення частинами або в кредит?")
               .answer!("Добрий день! Наразі доступна оплата карткою онлайн або при " \
                        "отриманні. Оплату частинами плануємо додати найближчим часом.")
FeedbackMessage.create!(name: "Андрій", email: "andrii@example.com",
                        subject: "Питання про товар",
                        body: "Чи підтримує Google Pixel 8 Pro eSIM українських операторів?")

puts "PhoneHub: #{Product.count} телефонів, #{ProductVariant.count} варіантів, " \
     "#{ActiveStorage::Attachment.count} фото, #{User.count} користувачі, " \
     "#{Order.count} замовлень, #{Review.count} відгуки"
