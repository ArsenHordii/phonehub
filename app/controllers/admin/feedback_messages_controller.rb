# Звернення покупців і відповіді менеджера (FR-6.2).
# Каркас: bin/rails g controller Admin::FeedbackMessages
# index show; дії — власний код.
class Admin::FeedbackMessagesController < Admin::BaseController
  def index
    @messages = FeedbackMessage.includes(:user).order(:status, created_at: :desc)
  end

  def show
    @message = FeedbackMessage.find(params[:id])
  end

  def update
    @message = FeedbackMessage.find(params[:id])
    if @message.answer!(params.expect(feedback_message: [ :reply ])[:reply])
      redirect_to admin_feedback_messages_path, notice: "Відповідь збережено."
    else
      render :show, status: :unprocessable_entity
    end
  end
end
