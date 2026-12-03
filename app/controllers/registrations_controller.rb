# Реєстрація покупця (FR-1.1–FR-1.3).
# Каркас: bin/rails g controller Registrations new;
# дії create і user_params — власний код.
class RegistrationsController < ApplicationController
  allow_unauthenticated_access
  rate_limit to: 10, within: 1.hour, only: :create,
             with: -> { redirect_to new_registration_url, alert: "Забагато спроб реєстрації. Спробуйте пізніше." }

  def new
    @user = User.new
  end

  def create
    @user = User.new(user_params)
    if @user.save
      start_new_session_for @user
      merge_guest_cart_into @user
      redirect_to after_authentication_url,
                  notice: "Обліковий запис створено. Вітаємо, #{@user.name}!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  private
    # Роль не приймається з форми — лише «покупець» за замовчуванням
    def user_params
      params.expect(user: %i[name email_address phone password
                             password_confirmation])
    end
end
