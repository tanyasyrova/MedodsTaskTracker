Rails.application.routes.draw do
  mount Rswag::Ui::Engine => "/api-docs"
  mount Rswag::Api::Engine => "/api-docs"
  namespace :api do
    namespace :v1 do
      resources :tasks, only: %i[index show create update destroy] do
        post "tags/:tag_id", to: "task_tags#create"
        delete "tags/:tag_id", to: "task_tags#destroy"

        patch "occurrences/:date/:event", to: "task_occurrences#update_status"
      end
        resources :task_occurrences, only: [ :index ]
    end
  end
end
