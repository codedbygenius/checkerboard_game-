Rails.application.routes.draw do
  resources :games, only: [:new, :create, :show] do
    member do
      post :move
      post :restart
      get :valid_moves
    end
  end

  root 'games#new'
end
