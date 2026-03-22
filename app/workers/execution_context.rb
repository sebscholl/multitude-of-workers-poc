class ExecutionContext
  attr_reader :input

  def initialize(input:)
    @input = input
  end

  # Expose model classes so evaluated code can reference them
  def User
    ::User
  end
end
