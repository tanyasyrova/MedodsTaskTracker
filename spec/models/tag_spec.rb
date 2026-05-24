require "rails_helper"

RSpec.describe Tag, type: :model do
  it "is invalid without name" do
    tag = described_class.new(system: false)

    expect(tag).not_to be_valid
    expect(tag.errors[:name]).to be_present
  end

  it "is invalid with duplicate name" do
    described_class.create!(name: "звонок", system: true)

    tag = described_class.new(name: "звонок", system: false)

    expect(tag).not_to be_valid
    expect(tag.errors[:name]).to be_present
  end

  it "does not allow updating system tag" do
    tag = described_class.create!(name: "операции", system: true)

    tag.name = "new name"

    expect(tag.save).to be(false)
    expect(tag.errors[:base]).to include("System tag cannot be changed")
  end

  it "does not allow destroying system tag" do
    tag = described_class.create!(name: "отчетность", system: true)

    expect(tag.destroy).to be(false)
    expect(tag.errors[:base]).to include("System tag cannot be deleted")
  end
end
