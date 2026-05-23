class Api::V1::TaskOccurrencesController < ApplicationController
  before_action :set_task, only: :update_status

  def index
    from, to = occurrence_date_range

    tasks = Task
      .where("due_date <= ?", to)
      .where("recurrence_ends_on IS NULL OR recurrence_ends_on >= ?", from)

      task_ids = tasks.pluck(:id)

      persisted_occurrences_by_task_id = TaskOccurrence
        .where(task_id: task_ids, occurrence_date: from..to)
        .group_by(&:task_id)

    occurrences = tasks.flat_map do |task|
      persisted_occurrences = persisted_occurrences_by_task_id.fetch(task.id, [])

      ::RecurringTasks::OccurrenceBuilder.new(
        task,
        from:,
        to:,
        persisted_occurrences:
      ).call
    end

    render json: occurrences
  end

  def update_status
    occurrence = @task.task_occurrences.find_or_create_by!(
      occurrence_date: params[:date]
    )

    event = permitted_event

    if occurrence.public_send(event)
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

  MAX_OCCURRENCE_RANGE_DAYS = 31

  def occurrence_date_range
    from = Date.iso8601(params.require(:from))
    to = Date.iso8601(params.require(:to))

    if from > to
      raise ActionController::BadRequest, "from must be before or equal to to"
    end

    if (to - from).to_i > MAX_OCCURRENCE_RANGE_DAYS
      raise ActionController::BadRequest, "Date range is too large"
    end

    [ from, to ]
  rescue Date::Error
    raise ActionController::BadRequest, "Invalid date format"
  end
end
