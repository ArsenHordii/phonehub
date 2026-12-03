# Порівняння характеристик телефонів (FR-3.5); список
# зберігається в сесії. Каркас: bin/rails g controller
# Comparisons show; дії — власний код.
class ComparisonsController < ApplicationController
  allow_unauthenticated_access

  LIMIT = 4

  def show
    found = Product.active.includes(:brand, :variants, photos_attachments: :blob)
                   .where(id: compare_ids).index_by(&:id)
    @products = compare_ids.filter_map { |id| found[id] }
    @rows = @products.flat_map { |p| p.specs.keys }.uniq
  end

  def add
    product = Product.active.find(params[:product_id])
    if compare_ids.include?(product.id)
      flash[:notice] = "«#{product.name}» вже в порівнянні"
    elsif compare_ids.size >= LIMIT
      flash[:alert] = "Порівнювати можна не більше #{LIMIT} телефонів"
    else
      session[:compare] = compare_ids + [ product.id ]
      flash[:notice] = "«#{product.name}» додано до порівняння"
    end
    redirect_back_or_to comparison_path
  end

  def remove
    session[:compare] = compare_ids - [ params[:product_id].to_i ]
    redirect_back_or_to comparison_path
  end

  def destroy
    session.delete(:compare)
    redirect_to comparison_path, notice: "Список порівняння очищено"
  end
end
