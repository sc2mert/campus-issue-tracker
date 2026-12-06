Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  devise_for :users, controllers: {
    omniauth_callbacks: "users/omniauth_callbacks"
  }

  root "dashboard#index"

  resources :issues do
    collection do
      get :map
      get :triage
      get :export
    end

    member do
      patch :update_status
      patch :assign
    end

    resources :comments, only: %i[create destroy]
    resource :upvote, only: %i[create destroy]
  end

  get "analytics", to: "analytics#index"
  get "analytics/export", to: "analytics#export"

  namespace :admin do
    resources :users, only: %i[index update]
    resources :buildings
  end

  namespace :api do
    namespace :v1 do
      resources :issues, only: %i[index show]
      get "metrics", to: "metrics#index"
    end
  end
end
