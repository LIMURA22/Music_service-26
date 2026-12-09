Rails.application.routes.draw do
  devise_for :users

  root "pages#promo"
  get "about", to: "pages#about"
  get "developers", to: "pages#developers"
  get "pages/about", to: redirect("/about")
  get "my_posts", to: "posts#my_posts"

  resources :posts do
    resources :comments, only: [ :create, :destroy ] do
      resource :like, only: [ :create, :destroy ]
    end
    resource :like, only: [ :create, :destroy ]
    resource :bookmark, only: [ :create, :destroy ]
  end

  resources :users, only: [ :show ], path: "musicians" do
    resource :subscription, only: [ :create, :destroy ]
  end
  resource :profile, only: [ :edit, :update ]

  resources :communities do
    resource :membership, only: [ :create, :destroy ]
  end
  resources :collections, only: [ :index, :show, :create, :destroy ]
  resources :collab_boards

  namespace :admin do
    resources :posts, only: [ :index ] do
      member do
        patch :approve
        patch :reject
      end
    end
    resources :comments, only: [ :index, :destroy ] do
      member do
        patch :restore
      end
    end
  end

  namespace :api, defaults: { format: :json } do
    namespace :v1 do
      root "root#index"
      resources :posts, only: [ :index, :show ] do
        resources :comments, only: [ :index ]
      end
      resources :categories, only: [ :index, :show ]
      resources :tags, only: [ :index, :show ]
      resources :users, only: [ :show ]
      resources :collab_boards, only: [ :index, :show ]
      resources :communities, only: [ :index, :show ]
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
