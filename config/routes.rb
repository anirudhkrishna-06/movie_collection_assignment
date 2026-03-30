Rails.application.routes.draw do
  get "home/index"
  root "home#index"
  get "/login", to: "sessions#new"
  get '/auth/:provider/callback', to: 'sessions#create'
  get '/auth/failure', to: 'sessions#failure'

  delete '/logout', to: 'sessions#destroy'

  resources :movies  do
    member do
      get 'delete'
    end
  end
end
