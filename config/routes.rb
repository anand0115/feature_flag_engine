Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      resources :feature_flags, param: :name, only: [:index, :show, :create, :update] do
        member do
          post :evaluate
          post :override
          delete :remove_override
        end
      end
    end
  end
end
