require "rails_helper"

RSpec.describe TaskOccurrence, type: :model do
  let(:task) do
    Task.create!(
      title: "Daily round",
      description: "Check patients",
      due_date: Date.current,
      status: "planned",
      recurrence_type: "none"
    )
  end

  it "is invalid without occurrence_date" do
    occurrence = described_class.new(task: task, status: "planned")

    expect(occurrence).not_to be_valid
    expect(occurrence.errors[:occurrence_date]).to be_present
  end

  it "sets planned status by default" do
    occurrence = described_class.new(task: task, occurrence_date: Date.current)

    expect(occurrence).to be_valid
    expect(occurrence.status).to eq("planned")
  end

  it "does not allow duplicate occurrence date for the same task" do
    described_class.create!(
      task: task,
      occurrence_date: Date.current,
      status: "planned"
    )

    duplicate = described_class.new(
      task: task,
      occurrence_date: Date.current,
      status: "planned"
    )

    expect(duplicate).not_to be_valid
    expect(duplicate.errors[:occurrence_date]).to be_present
  end
end
