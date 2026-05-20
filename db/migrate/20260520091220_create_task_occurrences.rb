class CreateTaskOccurrences < ActiveRecord::Migration[8.1]
  def change
    create_table :task_occurrences do |t|
      t.references :task, null: false, foreign_key: true
      t.date :occurrence_date
      t.string :status
      t.boolean :canceled
      t.time :shifted_time

      t.timestamps
    end
  end
end
