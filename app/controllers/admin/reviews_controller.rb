# Модерація відгуків (FR-5.2). Каркас: bin/rails g controller
# Admin::Reviews index; дії — власний код.
class Admin::ReviewsController < Admin::BaseController
  def index
    @reviews = Review.includes(:product, :user).order(:approved, created_at: :desc)
    @reviews = @reviews.pending if params[:filter] == "pending"
  end

  def update
    review = Review.find(params[:id])
    approved = params.expect(review: [ :approved ])[:approved] == "1"
    review.update!(approved:)
    redirect_to admin_reviews_path(filter: params[:filter]),
                notice: approved ? "Відгук опубліковано." : "Відгук приховано."
  end

  def destroy
    Review.find(params[:id]).destroy
    redirect_to admin_reviews_path(filter: params[:filter]), notice: "Відгук видалено."
  end
end
