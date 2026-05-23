class TaskOccurrence < ApplicationRecord
  belongs_to :task

  state_machine :status, initial: :planned do
    event :start do
      transition planned: :in_progress
    end

    event :complete do
      transition [ :planned, :in_progress ] => :done
    end

    event :cancel do
      transition [ :planned, :in_progress ] => :canceled
    end

    event :reopen do
      transition [ :done, :canceled ] => :planned
    end
  end

  validates :occurrence_date, presence: true
  validates :occurrence_date, uniqueness: { scope: :task_id }
  validates :status, presence: true
end
