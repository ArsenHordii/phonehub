# Каталог, пошук, фільтри та сторінка телефону (FR-3.1–FR-3.4).
# Каркас: bin/rails g controller Products index show;
# дії та фільтрація — власний код.
class ProductsController < ApplicationController
  allow_unauthenticated_access

  FILTERS = %i[q brand os ram storage nfc in_stock price_from price_to].freeze

  def index
    @category = Category.find_by!(slug: params[:category]) if params[:category]
    @products = Product.active
      .includes(:brand, :variants, :approved_reviews, photos_attachments: :blob)
      .then { |scope| @category ? scope.where(category: @category) : scope }
      .search(params[:q])
      .with_brands(params[:brand]).with_os(params[:os])
      .with_ram(params[:ram]).with_storage(params[:storage])
      .with_nfc(params[:nfc]).in_stock_only(params[:in_stock])
      .price_between(params[:price_from], params[:price_to])
      .sorted(params[:sort])
    @filtered = FILTERS.any? { |key| params[key].present? }
  end

  def show
    @product = Product.active.includes(:brand, :category, :variants,
                                       photos_attachments: :blob)
                      .find_by!(slug: params[:id])
    @variant = @product.variants.find { |v| v.id == params[:variant].to_i } ||
               @product.default_variant
    @reviews = @product.approved_reviews.includes(:user)
    @review = @product.reviews.new
    @tab = params[:tab].presence_in(%w[description specs reviews]) || "description"
    @similar = Product.active.where(category: @product.category)
                      .where.not(id: @product.id)
                      .includes(:brand, :variants, :approved_reviews,
                                photos_attachments: :blob)
                      .sorted("popular").limit(4)
  end
end
