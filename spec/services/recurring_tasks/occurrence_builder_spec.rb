require "rails_helper"

RSpec.describe RecurringTasks::OccurrenceBuilder do
  def build_task(attributes = {})
    Task.create!(
      {
        title: "Task",
        description: "Description",
        due_date: Date.new(2026, 5, 1),
        status: "planned",
        recurrence_type: "none"
      }.merge(attributes)
    )
  end

  def occurrence_dates_for(task, from: Date.new(2026, 5, 1), to: Date.new(2026, 5, 7), persisted_occurrences: [])
    described_class.new(task, from:, to:, persisted_occurrences:).call.pluck(:occurrence_date)
  end

  it "returns due date for non-recurring task inside requested range" do
    task = build_task(recurrence_type: "none")

    expect(occurrence_dates_for(task)).to eq([ Date.new(2026, 5, 1) ])
  end

  it "generates daily occurrences using recurrence interval" do
    task = build_task(recurrence_type: "daily", recurrence_interval: 2)

    expect(occurrence_dates_for(task)).to eq([
      Date.new(2026, 5, 1),
      Date.new(2026, 5, 3),
      Date.new(2026, 5, 5),
      Date.new(2026, 5, 7)
    ])
  end

  it "generates monthly occurrences by configured day of month" do
    task = build_task(
      due_date: Date.new(2026, 1, 1),
      recurrence_type: "monthly",
      recurrence_day_of_month: 15
    )

    dates = occurrence_dates_for(
      task,
      from: Date.new(2026, 1, 1),
      to: Date.new(2026, 3, 31)
    )

    expect(dates).to eq([
      Date.new(2026, 1, 15),
      Date.new(2026, 2, 15),
      Date.new(2026, 3, 15)
    ])
  end

  it "skips months without configured day of month" do
    task = build_task(
      due_date: Date.new(2026, 1, 1),
      recurrence_type: "monthly",
      recurrence_day_of_month: 31
    )

    dates = occurrence_dates_for(
      task,
      from: Date.new(2026, 1, 1),
      to: Date.new(2026, 3, 31)
    )

    expect(dates).to eq([
      Date.new(2026, 1, 31),
      Date.new(2026, 3, 31)
    ])
  end

  it "returns specific dates only inside requested range" do
    task = build_task(
      recurrence_type: "specific_dates",
      recurrence_dates: [
        Date.new(2026, 4, 30),
        Date.new(2026, 5, 2),
        Date.new(2026, 5, 5),
        Date.new(2026, 5, 8)
      ]
    )

    expect(occurrence_dates_for(task)).to eq([
      Date.new(2026, 5, 2),
      Date.new(2026, 5, 5)
    ])
  end

  it "generates even day occurrences" do
    task = build_task(recurrence_type: "even_days")

    expect(occurrence_dates_for(task, to: Date.new(2026, 5, 5))).to eq([
      Date.new(2026, 5, 2),
      Date.new(2026, 5, 4)
    ])
  end

  it "generates odd day occurrences" do
    task = build_task(recurrence_type: "odd_days")

    expect(occurrence_dates_for(task, to: Date.new(2026, 5, 5))).to eq([
      Date.new(2026, 5, 1),
      Date.new(2026, 5, 3),
      Date.new(2026, 5, 5)
    ])
  end

  it "uses persisted occurrence status for a concrete date" do
    task = build_task(recurrence_type: "daily", recurrence_interval: 1)

    occurrence = TaskOccurrence.create!(
      task: task,
      occurrence_date: Date.new(2026, 5, 2),
      status: "done"
    )

    result = described_class.new(
      task,
      from: Date.new(2026, 5, 1),
      to: Date.new(2026, 5, 3),
      persisted_occurrences: [ occurrence ]
    ).call

    persisted_date = result.find { |item| item[:occurrence_date] == Date.new(2026, 5, 2) }

    expect(persisted_date[:status]).to eq("done")
    expect(persisted_date[:persisted]).to be(true)
    expect(persisted_date[:occurrence_id]).to eq(occurrence.id)
  end

  it "does not generate occurrences after recurrence end date" do
    task = build_task(
      recurrence_type: "daily",
      recurrence_interval: 1,
      recurrence_ends_on: Date.new(2026, 5, 3)
    )

    expect(occurrence_dates_for(task)).to eq([
      Date.new(2026, 5, 1),
      Date.new(2026, 5, 2),
      Date.new(2026, 5, 3)
    ])
  end
end
