SYSTEM_TAGS = [
  "отчетность",
  "операции",
  "звонок"
].freeze

SYSTEM_TAGS.each do |tag_name|
  Tag.find_or_create_by!(name: tag_name) do |tag|
    tag.system = true
  end
end
