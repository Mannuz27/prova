Rails.application.routes.draw do
  devise_for :users, controllers: {
    omniauth_callbacks: 'users/omniauth_callbacks'
  }
  root 'pages#home'
  get    '/search',    to: 'searches#index',   as: :search
  get    '/dashboard', to: 'dashboard#index',  as: :dashboard
  get    '/profile',   to: 'profiles#show',    as: :profile
  get    '/profile/edit', to: 'profiles#edit', as: :edit_profile
  patch  '/profile',   to: 'profiles#update'
  resources :saved_searches, only: [:create, :destroy]
end