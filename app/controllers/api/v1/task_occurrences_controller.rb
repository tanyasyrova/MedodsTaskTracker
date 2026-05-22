class Api::V1::TaskOccurrencesController < ApplicationController
  before_action :set_task, only: :update_status

  def index
    from = params.require(:from)
    to = params.require(:to)

    tasks = Task.includes(:task_occurrences).all
    occurrences = tasks.flat_map do |task|
      ::RecurringTasks::OccurrenceBuilder.new(task, from:, to:).call
    end

    render json: occurrences
  end

  def update_status
    occurrence = @task.task_occurrences.find_or_create_by!(
      occurrence_date: params[:date]
    )

    event = permitted_event

    if occurrence.public_send("#{event}!")
      render json: occurrence
    else
      render json: { errors: occurrence.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def set_task
    @task = Task.find(params[:task_id])
  end

  def permitted_event
    event = params[:event].to_s

    return event if %w[start complete cancel reopen].include?(event)

    raise ActionController::BadRequest, "Unsupported event"
  end
end
