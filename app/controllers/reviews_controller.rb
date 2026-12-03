# Відгуки покупців (FR-5). Каркас: bin/rails g controller
# Reviews index; дії — власний код.
class ReviewsController < ApplicationController
  allow_unauthenticated_access only: :index

  def index
    @reviews = Review.approved.recent.includes(:user, product: { photos_attachments: :blob })
    @average = Review.approved.average(:rating)&.round(1)
  end

  # FR-5.1–FR-5.2: лише покупець; відгук чекає модерації
  def create
    @product = Product.active.find_by!(slug: params[:product_id])
    @review = @product.reviews.new(review_params.merge(user: Current.user))
    if @review.save
      redirect_to product_path(@product, tab: "reviews"),
                  notice: "Дякуємо! Відгук з'явиться після перевірки модератором."
    else
      redirect_to product_path(@product, tab: "reviews"),
                  alert: @review.errors.full_messages.to_sentence
    end
  end

  private
    def review_params = params.expect(review: %i[rating body])
end
