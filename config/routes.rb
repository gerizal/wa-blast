Rails.application.routes.draw do
  root "home#index"

  devise_for :users, controllers: {
    registrations: "users/registrations",
    sessions: "users/sessions"
  }

  get "dashboard", to: "dashboard#index"

  resource :whatsapp_session, only: [:show, :create, :destroy] do
    post :refresh_qr
  end

  resources :contacts do
    collection do
      post :import_csv
    end
  end

  resources :templates
  resources :campaigns do
    member do
      post :start
      post :pause
      post :resume
    end
  end

  namespace :admin do
    root "dashboard#index"
    resources :users do
      member do
        patch :toggle_role
      end
    end
    resources :campaigns, only: [:index, :show]
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
