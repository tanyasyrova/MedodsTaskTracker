class Task < ApplicationRecord
  validates :title, presence: true
  validates :due_date, presence: true
  validates :status, presence: true
end
