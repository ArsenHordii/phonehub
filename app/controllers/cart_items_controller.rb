# Додавання, зміна кількості та видалення позицій кошика
# (FR-4.1–FR-4.3). Каркас: bin/rails g controller CartItems;
# дії — власний код.
class CartItemsController < ApplicationController
  allow_unauthenticated_access
  before_action :set_item, only: %i[update destroy]

  def create
    variant = ProductVariant.joins(:product).merge(Product.active)
                            .find(params[:product_variant_id])
    unless variant.in_stock?
      return redirect_back_or_to variant.product, alert: "«#{variant.full_name}» тимчасово немає в наявності."
    end
    item = current_cart!.add(variant, params.fetch(:quantity, 1))
    if item.persisted? && item.errors.empty?
      redirect_back_or_to cart_path, notice: "«#{variant.full_name}» додано до кошика."
    else
      redirect_back_or_to variant.product, alert: item.errors.full_messages.to_sentence
    end
  end

  def update
    quantity = params[:quantity].to_i
    if quantity <= 0
      @item.destroy
    elsif !@item.update(quantity:)
      flash[:alert] = @item.errors.full_messages.to_sentence
    end
    redirect_to cart_path
  end

  def destroy
    @item.destroy
    redirect_to cart_path, notice: "Позицію видалено з кошика."
  end

  private
    def set_item
      @item = current_cart.items.find(params[:id])
    end
end
