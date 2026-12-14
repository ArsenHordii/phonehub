# Наповнення каталогу: будь-які товари, фото та варіанти (FR-7.3).
# Каркас: bin/rails g controller Admin::Products index new edit;
# дії, вкладені варіанти та робота з фото — власний код.
class Admin::ProductsController < Admin::BaseController
  before_action :set_product, only: %i[edit update destroy]

  def index
    @products = Product.includes(:brand, :category, :variants, photos_attachments: :blob)
                       .search(params[:q]).order(:name)
    @products = @products.where(category: Category.find_by(slug: params[:category])) if params[:category].present?
  end

  def new
    @product = Product.new(active: true, category: Category.find_by(slug: params[:category]))
    @product.variants.build
  end

  def create
    @product = Product.new(product_params)
    if @product.save
      redirect_to edit_admin_product_path(@product), notice: "Товар «#{@product.name}» додано до каталогу."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @product.update(product_params)
      redirect_to edit_admin_product_path(@product), notice: "Зміни збережено."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # Товар, що вже є в замовленнях, не видаляється, а ховається
  def destroy
    if @product.ordered?
      @product.update_columns(active: false)
      redirect_to admin_products_path, notice: "«#{@product.name}» є в замовленнях, тому його приховано з каталогу."
    else
      @product.destroy!
      redirect_to admin_products_path, notice: "«#{@product.name}» видалено."
    end
  end

  private
    def set_product
      @product = Product.find_by!(slug: params[:id])
    end

    def product_params
      params.expect(product: [
        :name, :category_id, :brand_id, :description, :os, :screen_size,
        :display_type, :resolution, :processor, :ram_gb, :main_camera_mp,
        :front_camera_mp, :battery_mah, :sim_count, :nfc, :release_year,
        :active, :photo_credit, :extra_specs, photos: [],
        variants_attributes: [ [ :id, :storage_gb, :color, :color_hex, :price,
                                 :old_price, :stock, :_destroy ] ]
      ])
    end
end
