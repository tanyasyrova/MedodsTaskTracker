class Task < ApplicationRecord
  has_many :task_tags, dependent: :destroy
  has_many :tags, through: :task_tags
  has_many :task_occurrences, dependent: :destroy

  RECURRENCE_TYPES = %w[
    none
    daily
    monthly
    specific_dates
    even_days
    odd_days
  ].freeze

  validates :title, presence: true
  validates :due_date, presence: true
  validates :status, presence: true
  validates :recurrence_type, inclusion: { in: RECURRENCE_TYPES }
  validates :recurrence_interval, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true
  validates :recurrence_day_of_month,
            numericality: {
              only_integer: true,
              greater_than_or_equal_to: 1,
              less_than_or_equal_to: 31
            },
            allow_nil: true

  scope :by_status, ->(status) { where(status:) }
  scope :by_date_range, ->(from, to) { where(due_date: from..to) }
end
