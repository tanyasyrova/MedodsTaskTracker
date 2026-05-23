class AddUniqueIndexesToCriticalRelations < ActiveRecord::Migration[8.1]
  def change
    add_index :tags, :name, unique: true

    add_index :task_tags,
              [ :task_id, :tag_id ],
              unique: true

    add_index :task_occurrences,
              [ :task_id, :occurrence_date ],
              unique: true
  end
end
