require "rails_helper"

RSpec.describe Tag, type: :model do
  it "is invalid without name" do
    tag = described_class.new(system: false)

    expect(tag).not_to be_valid
    expect(tag.errors[:name]).to be_present
  end

  it "is invalid with duplicate name" do
    described_class.create!(name: "duplicate-test-tag", system: false)

    tag = described_class.new(name: "duplicate-test-tag", system: false)

    expect(tag).not_to be_valid
    expect(tag.errors[:name]).to be_present
  end

  it "does not allow updating system tag" do
    tag = described_class.find_or_create_by!(name: "операции") do |system_tag|
      system_tag.system = true
    end

    tag.name = "new name"

    expect(tag.save).to be(false)
    expect(tag.errors[:base]).to include("System tag cannot be changed")
  end

  it "does not allow destroying system tag" do
    tag = described_class.find_or_create_by!(name: "отчетность") do |system_tag|
      system_tag.system = true
    end

    expect(tag.destroy).to be(false)
    expect(tag.errors[:base]).to include("System tag cannot be deleted")
  end
end
