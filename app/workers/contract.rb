class Contract
  class Violation < StandardError; end

  Field = Data.define(:name, :type, :required)

  attr_reader :fields

  def initialize
    @fields = []
  end

  def requires(name, type: :string)
    @fields << Field.new(name: name, type: type, required: true)
  end

  def optional(name, type: :string)
    @fields << Field.new(name: name, type: type, required: false)
  end

  def validate!(data)
    fields.each do |field|
      if field.required && !data.key?(field.name)
        raise Violation, "Missing required field: #{field.name}"
      end
    end
    true
  end

  def validate_output!(data)
    fields.each do |field|
      value = data[field.name]
      if field.required && value.nil?
        raise Violation, "Missing required output field: #{field.name}"
      end
      if value && field.type.is_a?(Class) && !value.is_a?(field.type)
        raise Violation, "Output field #{field.name} expected #{field.type}, got #{value.class}"
      end
    end
    true
  end

  def describe
    if fields.size == 1 && fields.first.type.is_a?(Class)
      field = fields.first
      "The code must return a single #{field.type} instance directly (not wrapped in a Hash)."
    else
      fields.map do |f|
        "#{f.required ? 'required' : 'optional'} :#{f.name} (#{f.type})"
      end.join("\n")
    end
  end
end
