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
    resources :messages, only: [ :create ]
  end

  # Players join with the Keeper's invite code
  get "join" => "members#new", as: :join
  post "join" => "members#create"

  resources :members
  resources :scenes do
    member do
      patch :make_current
      get :map_editor
      patch :map_drawing
    end

    resources :clues, only: [ :create ]
    resources :tokens, only: [ :create ]
  end

  resources :clues do
    patch :reveal, on: :member
  end

  resources :clue_reveals
  resources :tokens
  resources :messages
  resources :dice_rolls

  # AI clue assistant (bring your own API key)
  get "ai_settings" => "ai#settings", as: :ai_settings
  post "ai/test" => "ai#test", as: :ai_test
  post "scenes/:scene_id/clue_suggestions" => "ai#clue_suggestions", as: :scene_clue_suggestions
end
