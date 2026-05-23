module RecurringTasks
  class OccurrenceBuilder
    def initialize(task, from:, to:, persisted_occurrences: [])
      @task = task
      @from = Date.parse(from.to_s)
      @to = Date.parse(to.to_s)
      @persisted_occurrences = persisted_occurrences
    end

    def call
      occurrence_dates.map do |date|
        persisted_occurrence = persisted_occurrences_by_date[date]

        {
          task_id: task.id,
          title: task.title,
          description: task.description,
          occurrence_date: date,
          status: persisted_occurrence&.status || task.status,
          persisted: persisted_occurrence.present?,
          occurrence_id: persisted_occurrence&.id
        }
      end
    end

    private

    attr_reader :task, :from, :to, :persisted_occurrences

    def occurrence_dates
      dates =
        case task.recurrence_type
        when "none"
          [ task.due_date ]
        when "daily"
          daily_dates
        when "monthly"
          monthly_dates
        when "specific_dates"
          task.recurrence_dates
        when "even_days"
          dates_by_day_parity(even: true)
        when "odd_days"
          dates_by_day_parity(even: false)
        else
          []
        end

      dates.compact.select { |date| date.between?(lower_bound, effective_to) }
    end

    def effective_to
      [ to, task.recurrence_ends_on ].compact.min
    end

    def daily_dates
      interval = task.recurrence_interval.presence || 1
      return [] unless interval.positive?

      dates = []
      current_date = task.due_date

      while current_date <= effective_to
        dates << current_date if current_date >= from
        current_date += interval.days
      end

      dates
    end

    def monthly_dates
      day = task.recurrence_day_of_month || task.due_date.day
      dates = []
      current_date = Date.new(lower_bound.year, lower_bound.month, 1)

      while current_date <= effective_to
        if day <= current_date.end_of_month.day
          dates << Date.new(current_date.year, current_date.month, day)
        end

        current_date = current_date.next_month
      end

      dates
    end

    def dates_by_day_parity(even:)
      (lower_bound..effective_to).select do |date|
        even ? date.day.even? : date.day.odd?
      end
    end

    def persisted_occurrences_by_date
      @persisted_occurrences_by_date ||= persisted_occurrences.index_by(&:occurrence_date)
    end

    def lower_bound
      [ from, task.due_date ].max
    end
  end
end
