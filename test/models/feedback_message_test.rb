require "test_helper"

# Модульні тести звернень (FR-6) — власний код
class FeedbackMessageTest < ActiveSupport::TestCase
  test "відповідь менеджера змінює статус" do
    message = feedback_messages(:question)
    assert message.answer!("Так, eSIM підтримується.")
    assert message.reload.answered?
    assert_not_nil message.replied_at
    assert_equal "відповідь надано", message.status_label
  end

  test "порожня відповідь не зберігається і статус не змінюється" do
    message = feedback_messages(:question)
    assert_not message.answer!("")
    assert message.pending?
    assert_nil message.replied_at
    assert message.errors.added?(:reply, :blank)
  end

  test "тема — лише з переліку, текст не коротший за 10 символів" do
    message = FeedbackMessage.new(name: "Ан", email: "a@b.ua", subject: "Спам", body: "Привіт")
    assert_not message.valid?
    assert message.errors.include?(:subject)
    assert message.errors.of_kind?(:body, :too_short)
  end
end
