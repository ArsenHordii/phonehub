# Головна сторінка (FR-3.1).
# Каркас: bin/rails g controller Home index; дія — власний код.
class HomeController < ApplicationController
  allow_unauthenticated_access

  def index
    products = Product.active.includes(:brand, :variants, :approved_reviews,
                                       photos_attachments: :blob)
    @bestsellers = products.sorted("popular").limit(8)
    @deals = products.where(id: ProductVariant.where.not(old_price: nil)
                                              .where("stock > 0").select(:product_id))
                     .sorted("popular").limit(4)
    @promo = Product.active.find_by(slug: "samsung-galaxy-s24-ultra") || @bestsellers.first
    @categories = Category.ordered.includes(:products)
    @brands = Brand.ordered
  end
end
