# Згенеровано: bin/rails generate authentication; ліміт спроб
# (NFR-3), перенесення кошика (FR-4.4), перехід персоналу до
# панелі та повідомлення українською — власний код.
class SessionsController < ApplicationController
  allow_unauthenticated_access only: %i[ new create ]
  rate_limit to: 5, within: 15.minutes, only: :create, with: -> { redirect_to new_session_url, alert: "Забагато спроб входу. Спробуйте через 15 хвилин." }

  def new
  end

  def create
    if user = User.authenticate_by(params.permit(:email_address, :password))
      start_new_session_for user
      merge_guest_cart_into user
      redirect_to user.staff? ? admin_root_path : after_authentication_url,
                  notice: "Вітаємо, #{user.name}!"
    else
      redirect_to new_session_path, alert: "Неправильний email або пароль."
    end
  end

  def destroy
    terminate_session
    redirect_to root_path, notice: "Ви вийшли з облікового запису."
  end
end
