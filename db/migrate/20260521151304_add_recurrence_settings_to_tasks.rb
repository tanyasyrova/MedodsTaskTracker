class AddRecurrenceSettingsToTasks < ActiveRecord::Migration[8.1]
  def change
    add_column :tasks, :recurrence_interval, :integer
    add_column :tasks, :recurrence_day_of_month, :integer
    add_column :tasks, :recurrence_dates, :date, array: true, default: []
    add_column :tasks, :recurrence_ends_on, :date
  end
end
