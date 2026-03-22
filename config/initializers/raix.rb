Raix.configure do |config|
  config.model = "anthropic/claude-sonnet-4"
  config.temperature = 0.0

  RubyLLM.configure do |llm|
    llm.openrouter_api_key = ENV["OPENROUTER_API_KEY"]
  end
end
