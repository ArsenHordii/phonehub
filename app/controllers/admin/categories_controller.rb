# Категорії каталогу: менеджер створює будь-які категорії товарів (FR-7.3).
class Admin::CategoriesController < Admin::BaseController
  before_action :set_category, only: %i[edit update destroy]

  def index
    @categories = Category.ordered.left_joins(:products).group(:id)
                          .select("categories.*, COUNT(products.id) AS products_count")
  end

  def new
    @category = Category.new(position: (Category.maximum(:position) || 0) + 1)
  end

  def create
    @category = Category.new(category_params)
    if @category.save
      redirect_to admin_categories_path, notice: "Категорію «#{@category.name}» додано."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @category.update(category_params)
      redirect_to admin_categories_path, notice: "Зміни збережено."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # Категорію з товарами видалити не можна
  def destroy
    if @category.destroy
      redirect_to admin_categories_path, notice: "Категорію «#{@category.name}» видалено."
    else
      redirect_to admin_categories_path, alert: "У категорії «#{@category.name}» є товари, тому її не можна видалити."
    end
  end

  private
    def set_category
      @category = Category.find_by!(slug: params[:id])
    end

    def category_params
      params.expect(category: %i[name description position])
    end
end
