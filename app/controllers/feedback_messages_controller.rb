# Контакти, форма зворотного зв'язку та «Мої звернення» (FR-6).
# Каркас: bin/rails g controller FeedbackMessages index new;
# дії — власний код.
class FeedbackMessagesController < ApplicationController
  allow_unauthenticated_access only: %i[new create]

  def index
    @messages = Current.user.feedback_messages
  end

  def new
    @message = FeedbackMessage.new(name: Current.user&.name,
                                   email: Current.user&.email_address,
                                   subject: params[:subject])
  end

  def create
    @message = FeedbackMessage.new(message_params.merge(user: Current.user))
    if @message.save
      if Current.user
        redirect_to feedback_messages_path, notice: "Звернення надіслано. Відповідь з'явиться тут і на email."
      else
        redirect_to contacts_path, notice: "Звернення надіслано. Ми відповімо на #{@message.email}."
      end
    else
      render :new, status: :unprocessable_entity
    end
  end

  private
    def message_params
      params.expect(feedback_message: %i[name email subject body])
    end
end
