# Згенеровано: bin/rails generate authentication;
# тема листа українською — власний код.
class PasswordsMailer < ApplicationMailer
  def reset(user)
    @user = user
    mail subject: "PhoneHub: відновлення пароля", to: user.email_address
  end
end
