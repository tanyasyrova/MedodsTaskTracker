require "rails_helper"

RSpec.describe TaskTag, type: :model do
  let(:task) do
    Task.create!(
      title: "Call patient",
      description: "Follow up",
      due_date: Date.current,
      status: "planned",
      recurrence_type: "none"
    )
  end

  let(:tag) { Tag.create!(name: "task-tag-spec-tag", system: false) }

  it "is valid with task and tag" do
    task_tag = described_class.new(task: task, tag: tag)

    expect(task_tag).to be_valid
  end

  it "does not allow duplicate tag for the same task" do
    described_class.create!(task: task, tag: tag)

    duplicate = described_class.new(task: task, tag: tag)

    expect(duplicate).not_to be_valid
    expect(duplicate.errors[:tag_id]).to be_present
  end
end
