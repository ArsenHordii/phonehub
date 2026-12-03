# Профіль покупця: контакти та зміна пароля (FR-1.4).
# Каркас: bin/rails g controller Profiles edit; дії — власний код.
class ProfilesController < ApplicationController
  def edit
    @user = Current.user
  end

  def update
    @user = Current.user
    attrs = profile_params
    if attrs[:password].blank?
      attrs = attrs.except(:password, :password_confirmation)
    elsif !@user.authenticate(params.dig(:user, :current_password).to_s)
      @user.assign_attributes(attrs.except(:password, :password_confirmation))
      @user.errors.add(:current_password, :wrong)
      return render :edit, status: :unprocessable_entity
    end

    if @user.update(attrs)
      # Після зміни пароля закриваються сесії на інших пристроях
      @user.sessions.where.not(id: Current.session.id).destroy_all if attrs[:password]
      redirect_to edit_profile_path, notice: "Профіль оновлено."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private
    def profile_params
      params.expect(user: %i[name email_address phone password password_confirmation])
    end
end
