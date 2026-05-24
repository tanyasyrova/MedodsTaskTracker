require "rails_helper"

RSpec.describe Task, type: :model do
  it "is invalid when recurrence_day_of_month is less than 1" do
    task = described_class.new(
      title: "Monthly report",
      due_date: Date.current,
      status: "planned",
      recurrence_type: "monthly",
      recurrence_day_of_month: 0
    )

    expect(task).not_to be_valid
    expect(task.errors[:recurrence_day_of_month]).to be_present
  end

  it "is invalid when recurrence_day_of_month is greater than 31" do
    task = described_class.new(
      title: "Monthly report",
      due_date: Date.current,
      status: "planned",
      recurrence_type: "monthly",
      recurrence_day_of_month: 32
    )

    expect(task).not_to be_valid
  end
end
