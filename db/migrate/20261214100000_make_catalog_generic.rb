# Каталог для будь-яких товарів: бренд необов'язковий,
# довільні характеристики у форматі «Назва: значення»
class MakeCatalogGeneric < ActiveRecord::Migration[8.1]
  def change
    change_column_null :products, :brand_id, true
    add_column :products, :extra_specs, :text
  end
end
