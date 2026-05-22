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

  scope :by_status, ->(status) { where(status:) }
  scope :by_date_range, ->(from, to) { where(due_date: from..to) }
end
