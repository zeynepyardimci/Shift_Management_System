Rails.application.routes.draw do
  # API routes
  namespace :api do
    resources :assignments
    resources :users
    resources :shifts
    resources :locations
    resources :roles
    post '/login', to: 'sessions#create'
    delete '/logout', to: 'sessions#destroy'
    get '/me', to: 'sessions#show'
  end

  # Frontend route - let React router handle all non-API routes
  get '*path', to: 'frontend#index', constraints: ->(request) { !request.xhr? && request.format.html? }
  root 'frontend#index'
end