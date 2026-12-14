# Бренди (виробники) товарів: менеджер додає їх у панелі (FR-7.3).
class Admin::BrandsController < Admin::BaseController
  before_action :set_brand, only: %i[edit update destroy]

  def index
    @brands = Brand.ordered.left_joins(:products).group(:id)
                 .select("brands.*, COUNT(products.id) AS products_count")
  end

  def new
    @brand = Brand.new
  end

  def create
    @brand = Brand.new(brand_params)
    if @brand.save
      redirect_to admin_brands_path, notice: "Бренд «#{@brand.name}» додано."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @brand.update(brand_params)
      redirect_to admin_brands_path, notice: "Зміни збережено."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # Бренд, який мають товари, видалити не можна
  def destroy
    if @brand.destroy
      redirect_to admin_brands_path, notice: "Бренд «#{@brand.name}» видалено."
    else
      redirect_to admin_brands_path, alert: "Є товари бренду «#{@brand.name}», тому його не можна видалити."
    end
  end

  private
    def set_brand
      @brand = Brand.find_by!(slug: params[:id])
    end

    def brand_params
      params.expect(brand: %i[name country])
    end
end
