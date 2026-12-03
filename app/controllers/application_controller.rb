# Згенеровано: rails new, bin/rails generate authentication;
# поточний кошик, список порівняння та resume_session — власний код.
class ApplicationController < ActionController::Base
  include Authentication
  include CurrentCart
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Користувач відомий і на загальнодоступних сторінках
  before_action :resume_session
  helper_method :compare_ids

  private
    # FR-3.5: до 4 телефонів у порівнянні, список — у сесії
    def compare_ids = Array(session[:compare]).map(&:to_i)
end
