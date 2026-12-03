# Базовий контролер панелі керування: доступ лише персоналу
# (менеджер, адміністратор), керування ролями — лише
# адміністратору (FR-7, NFR-3) — власний код.
class Admin::BaseController < ApplicationController
  before_action :require_staff

  private
    def require_staff
      return if Current.user.staff?
      redirect_to root_path, alert: "Розділ доступний лише працівникам магазину."
    end

    def require_admin
      return if Current.user.admin?
      redirect_to admin_root_path, alert: "Дія доступна лише адміністратору."
    end
end
