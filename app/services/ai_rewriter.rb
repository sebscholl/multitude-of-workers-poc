class AiRewriter
  include Raix::ChatCompletion

  def initialize
    self.model = "anthropic/claude-sonnet-4"
    self.temperature = 0.0
  end

  def rewrite_on_error(worker_name:, job_description: nil, current_code:, error_class:, error_message:, error_backtrace:, input_data:, input_contract:, output_contract:)
    transcript << { system: system_prompt }
    transcript << { user: error_fix_prompt(worker_name, job_description, current_code, error_class, error_message, error_backtrace, input_data, input_contract, output_contract) }
    response = chat_completion
    extract_code(response)
  end

  def rewrite_on_message(worker_name:, job_description: nil, current_code:, message:, input_contract:, output_contract:)
    transcript << { system: system_prompt }
    transcript << { user: message_update_prompt(worker_name, job_description, current_code, message, input_contract, output_contract) }
    response = chat_completion
    extract_code(response)
  end

  private

  def extract_code(response)
    return nil if response.blank?

    # Try to find a ```ruby code block first — most reliable
    ruby_block = response.match(/```ruby\s*\n(.*?)```/m)
    return ruby_block[1].strip if ruby_block

    # Try any code block
    any_block = response.match(/```\s*\n(.*?)```/m)
    return any_block[1].strip if any_block

    # If the response looks like pure Ruby (no prose), use it directly
    lines = response.strip.lines
    if lines.all? { |l| l.strip.empty? || l.strip.start_with?("#") || !l.match?(/^[A-Z][a-z].*[.!?]$/) }
      return response.strip
    end

    # Response is prose with code mixed in — can't safely extract
    nil
  end

  def system_prompt
    <<~PROMPT
      You are a Ruby code generator. You output ONLY a Ruby code block. No explanations, no comments outside the code block, no JSON wrapping.

      Your response must be exactly:

      ```ruby
      <your ruby code here>
      ```

      Nothing else. No text before or after the code block.

      CONTEXT:
      The code will be executed via `instance_eval` on an ExecutionContext object that provides:
      - `input` — a Hash with symbolized keys
      - `User` — the User ActiveRecord model (columns: id, name, bio, description, birthday, created_at, updated_at)

      CONSTRAINTS:
      - Write ONLY the executable code body — no class/method definitions, no require statements
      - Access input values via `input[:field_name]`
      - The code must return a value matching the output contract
      - The input/output contracts are IMMUTABLE
    PROMPT
  end

  def error_fix_prompt(worker_name, job_description, current_code, error_class, error_message, error_backtrace, input_data, input_contract, output_contract)
    <<~PROMPT
      Fix this worker code. Reply with ONLY a ```ruby code block.

      WORKER: #{worker_name}
      #{"JOB DESCRIPTION: #{job_description}" if job_description}
      INPUT CONTRACT: #{input_contract}
      OUTPUT CONTRACT: #{output_contract}

      CURRENT CODE:
      ```ruby
      #{current_code}
      ```

      ERROR: #{error_class}: #{error_message}
      BACKTRACE: #{error_backtrace}
      INPUT DATA: #{input_data}
    PROMPT
  end

  def message_update_prompt(worker_name, job_description, current_code, message, input_contract, output_contract)
    <<~PROMPT
      Update this worker code per the instruction. Reply with ONLY a ```ruby code block.

      WORKER: #{worker_name}
      #{"JOB DESCRIPTION: #{job_description}" if job_description}
      INPUT CONTRACT: #{input_contract}
      OUTPUT CONTRACT: #{output_contract}

      CURRENT CODE:
      ```ruby
      #{current_code}
      ```

      INSTRUCTION: #{message}
    PROMPT
  end
end
