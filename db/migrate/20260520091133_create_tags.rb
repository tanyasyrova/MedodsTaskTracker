class CreateTags < ActiveRecord::Migration[8.1]
  def change
    create_table :tags do |t|
      t.string :name
      t.boolean :system

      t.timestamps
    end
  end
end
