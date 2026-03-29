Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  root "dashboard#show"

  resources :reports, only: :create
  resources :artifacts, only: :show
end
