# Користувачі та призначення ролей адміністратором (FR-7.4).
# Каркас: bin/rails g controller Admin::Users index;
# дії — власний код.
class Admin::UsersController < Admin::BaseController
  before_action :require_admin, only: :update

  def index
    @users = User.left_joins(:orders).group(:id)
                 .select("users.*, COUNT(orders.id) AS orders_count")
                 .order(:role, :name)
  end

  def update
    user = User.find(params[:id])
    if user == Current.user
      redirect_to admin_users_path, alert: "Не можна змінити власну роль."
    elsif user.update(role: params.expect(user: [ :role ])[:role])
      redirect_to admin_users_path, notice: "Роль #{user.name}: #{user.role_label}."
    else
      redirect_to admin_users_path, alert: user.errors.full_messages.to_sentence
    end
  end
end
