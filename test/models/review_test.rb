require "test_helper"

# Модульні тести відгуків (FR-5) — власний код
class ReviewTest < ActiveSupport::TestCase
  test "відгук можна залишити лише на придбаний телефон" do
    review = Review.new(product: products(:galaxy), user: users(:olena),
                        rating: 4, body: "Хороший телефон за свої гроші.")
    assert_not review.valid?
    assert review.errors.added?(:base, :not_purchased)
  end

  test "один відгук на телефон від покупця" do
    review = Review.new(product: products(:iphone), user: users(:olena),
                        rating: 4, body: "Ще один відгук про той самий телефон.")
    assert_not review.valid?
    assert_includes review.errors.full_messages.join, "ви вже залишили відгук на цей телефон"
  end

  test "новий відгук покупця чекає на модерацію" do
    reviews(:olena_iphone).destroy
    review = Review.create!(product: products(:iphone), user: users(:olena),
                            rating: 5, body: "Камера дуже добре знімає вночі.")
    assert_not review.approved?
    assert_includes Review.pending, review
  end

  test "оцінка від 1 до 5, текст від 10 символів" do
    review = Review.new(product: products(:iphone), user: users(:olena), rating: 6, body: "Коротко")
    assert_not review.valid?
    assert review.errors.include?(:rating)
    assert review.errors.of_kind?(:body, :too_short)
  end
end
