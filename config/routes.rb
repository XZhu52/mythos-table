Rails.application.routes.draw do
  resources :dice_rolls
  resources :messages
  resources :tokens
  resources :clue_reveals
  resources :clues
  resources :scenes
  resources :members
  resources :campaigns
  devise_for :users
  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check
end
