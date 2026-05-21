class Api::V1::TasksController < ApplicationController
  before_action :set_task, only: %i[show update destroy]

      def index
        tasks = Task.all

        tasks = tasks.where(status: params[:status]) if params[:status].present?

        tasks = tasks.where("due_date >= ?", params[:due_date_from]) if params[:due_date_from].present?
        tasks = tasks.where("due_date <= ?", params[:due_date_to]) if params[:due_date_to].present?

        render json: tasks
      end

      def show
        render json: @task
      end

      def create
        task = Task.new(task_params)

        if task.save
          render json: task, status: :created
        else
          render json: { errors: task.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        if @task.update(task_params)
          render json: @task
        else
          render json: { errors: @task.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        @task.destroy
        head :no_content
      end

      private

      def set_task
        @task = Task.find(params[:id])
      end

      def task_params
        params.require(:task).permit(
          :title,
          :description,
          :due_date,
          :status,
          :recurrence_type,
          :recurrence_interval,
          :recurrence_day_of_month,
          :recurrence_ends_on,
          recurrence_dates: []
        )
      end
end
