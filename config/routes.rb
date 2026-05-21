Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      resources :tasks, only: %i[index show create update destroy] do
        post "tags/:tag_id", to: "task_tags#create"
        delete "tags/:tag_id", to: "task_tags#destroy"

        resources :occurrences, controller: "task_occurrences", only: [] do
          member do
            patch :start
            patch :complete
            patch :cancel
            patch :reopen
          end
        end
      end
    end
  end
end
