# Сторінка кошика (FR-4.1–FR-4.3).
# Каркас: bin/rails g controller Carts show; дія — власний код.
class CartsController < ApplicationController
  allow_unauthenticated_access

  def show
    @items = current_cart.items.includes(product_variant: { product: { photos_attachments: :blob } })
  end
end
