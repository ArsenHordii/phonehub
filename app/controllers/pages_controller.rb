# Інформаційні сторінки «Доставка і оплата» та «Про магазин».
# Каркас: bin/rails g controller Pages delivery about;
# дозвіл гостям — власний код.
class PagesController < ApplicationController
  allow_unauthenticated_access

  def delivery
  end

  def about
  end
end
