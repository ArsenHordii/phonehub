# Згенеровано: bin/rails generate authentication;
# повідомлення українською — власний код.
class PasswordsController < ApplicationController
  allow_unauthenticated_access
  before_action :set_user_by_token, only: %i[ edit update ]

  def new
  end

  def create
    if user = User.find_by(email_address: params[:email_address])
      PasswordsMailer.reset(user).deliver_later
    end

    redirect_to new_session_path, notice: "Якщо такий email зареєстровано, ми надіслали лист з інструкціями."
  end

  def edit
  end

  def update
    if @user.update(params.permit(:password, :password_confirmation))
      redirect_to new_session_path, notice: "Пароль змінено. Увійдіть з новим паролем."
    else
      redirect_to edit_password_path(params[:token]), alert: "Паролі не збігаються або не відповідають вимогам."
    end
  end

  private
    def set_user_by_token
      @user = User.find_by_password_reset_token!(params[:token])
    rescue ActiveSupport::MessageVerifier::InvalidSignature
      redirect_to new_password_path, alert: "Посилання недійсне або застаріле."
    end
end
