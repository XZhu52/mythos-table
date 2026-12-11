Rails.application.routes.draw do
  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  root "campaigns#index"

  devise_for :users

  resources :campaigns do
    # The clue log: every clue revealed to me in this campaign (the Keeper sees all)
    get :clues, on: :member

    resources :scenes, only: [ :new, :create ]
  end

  # Players join with the Keeper's invite code
  get "join" => "members#new", as: :join
  post "join" => "members#create"

  resources :members
  resources :scenes do
    patch :make_current, on: :member

    resources :clues, only: [ :create ]
  end

  resources :clues do
    patch :reveal, on: :member
  end

  resources :clue_reveals
  resources :tokens
  resources :messages
  resources :dice_rolls
end
