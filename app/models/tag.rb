class Tag < ApplicationRecord
  has_many :task_tags, dependent: :destroy
  has_many :tasks, through: :task_tags

  validates :name, presence: true, uniqueness: true

  before_update :prevent_system_tag_changes, if: :system?
  before_destroy :prevent_system_tag_destroy, if: :system?

  private

  def prevent_system_tag_changes
    errors.add(:base, "System tag cannot be changed")
    throw(:abort)
  end

  def prevent_system_tag_destroy
    errors.add(:base, "System tag cannot be deleted")
    throw(:abort)
  end
end
