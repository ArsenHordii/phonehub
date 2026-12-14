Rails.application.routes.draw do
  # Маршрути PhoneHub. Згенеровано: session, passwords, up;
  # решта — власний код.
  root "home#index"

  resource :session
  resources :passwords, param: :token
  resource :registration, only: %i[new create]
  resource :profile, only: %i[edit update]

  # Каталог, картка телефону, відгуки, порівняння
  get "catalog(/:category)", to: "products#index", as: :catalog
  resources :products, only: :show do
    resources :reviews, only: :create
  end
  resources :reviews, only: :index
  resource :comparison, only: %i[show destroy] do
    post :add
    delete :remove
  end

  # Кошик, оформлення замовлення та демо-оплата
  resource :cart, only: :show
  resources :cart_items, only: %i[create update destroy]
  resources :orders, only: %i[index show new create] do
    patch :cancel, on: :member
    resource :payment, only: %i[new create]
  end

  # Зворотний зв'язок та інформаційні сторінки
  resources :feedback_messages, only: %i[index create]
  get "contacts", to: "feedback_messages#new"
  get "delivery", to: "pages#delivery"
  get "about", to: "pages#about"

  # Панель керування (менеджер, адміністратор)
  namespace :admin do
    root "dashboard#index"
    resources :products, except: :show
    resources :categories, except: :show
    resources :brands, except: :show
    resources :orders, only: %i[index show update]
    resources :reviews, only: %i[index update destroy]
    resources :feedback_messages, only: %i[index show update]
    resources :users, only: %i[index update]
  end

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check
end
