require "digest"

class BaseWorker
  class TerminalWorkerError < StandardError; end

  MAX_RETRIES = 3

  class << self
    attr_reader :_worker_name, :_job_description, :_input_contract, :_output_contract, :_initial_code

    def worker_name(name)
      @_worker_name = name
    end

    def job_description(desc)
      @_job_description = desc
    end

    def input_contract(&block)
      @_input_contract = Contract.new
      @_input_contract.instance_eval(&block)
    end

    def output_contract(&block)
      @_output_contract = Contract.new
      @_output_contract.instance_eval(&block)
    end

    def initial_code(code)
      @_initial_code = code
    end

    def register!
      @mutex = Mutex.new
      record = WorkerRecord.find_or_create_by!(worker_class_name: _worker_name)

      if record.versions.empty?
        checksum = Digest::SHA256.hexdigest(_initial_code)
        version = record.versions.create!(
          version_number: 0,
          code: _initial_code,
          checksum: checksum
        )
        record.update!(current_version_id: version.id)
      end

      @worker_record = record
      @current_code = record.current_version.code
      @current_version = record.current_version
    end

    def call(**input)
      register! unless @worker_record
      _input_contract.validate!(input)

      request_id = Thread.current[:request_id] || SecureRandom.uuid
      attempt = 0

      loop do
        begin
          result = execute(input)
          validate_and_record_success(result)
          return result
        rescue Contract::Violation, ActiveRecord::RecordInvalid
          raise
        rescue Exception => e
          raise if e.is_a?(SystemExit) || e.is_a?(SignalException) || e.is_a?(TerminalWorkerError)
          attempt += 1
          record_error(e, input, request_id)

          if attempt >= MAX_RETRIES
            raise TerminalWorkerError, "#{_worker_name} failed after #{MAX_RETRIES} attempts. Last error: #{e.message}"
          end

          rewrite_code_from_error(e, input)
        end
      end
    end

    def process_inbox!
      register! unless @worker_record
      @worker_record.reload
      pending = @worker_record.messages.pending.order(:created_at)
      return if pending.empty?

      pending.each do |message|
        new_code = AiRewriter.new.rewrite_on_message(
          worker_name: _worker_name,
          job_description: _job_description,
          current_code: @current_code,
          message: message.content,
          input_contract: _input_contract.describe,
          output_contract: _output_contract.describe
        )

        save_new_version(new_code) if new_code
        message.update!(status: "processed", processed_at: Time.current)
      end
    end

    def worker_record
      @worker_record&.reload
    end

    def current_code
      @current_code
    end

    def current_version
      @current_version
    end

    private

    def execute(input)
      context = ExecutionContext.new(input: input)
      context.instance_eval(@current_code)
    end

    def validate_and_record_success(result)
      if _output_contract.fields.size == 1
        field = _output_contract.fields.first
        if field.type.is_a?(Class) && result.is_a?(field.type)
          @worker_record.increment!(:successful_calls_count)
          return
        elsif field.type.is_a?(Class) && !result.is_a?(field.type)
          raise Contract::Violation, "Output expected #{field.type}, got #{result.class}"
        end
      end

      if result.is_a?(Hash)
        _output_contract.validate_output!(result)
      end

      @worker_record.increment!(:successful_calls_count)
    end

    def record_error(error, input, request_id)
      @worker_record.increment!(:error_count)
      @worker_record.error_reports.create!(
        worker_version: @current_version,
        request_id: request_id,
        error_class: error.class.name,
        error_message: error.message,
        error_backtrace: error.backtrace&.first(10)&.join("\n"),
        input_data: input.to_json
      )
    end

    def rewrite_code_from_error(error, input)
      new_code = AiRewriter.new.rewrite_on_error(
        worker_name: _worker_name,
        job_description: _job_description,
        current_code: @current_code,
        error_class: error.class.name,
        error_message: error.message,
        error_backtrace: error.backtrace&.first(5)&.join("\n"),
        input_data: input.to_json,
        input_contract: _input_contract.describe,
        output_contract: _output_contract.describe
      )

      save_new_version(new_code) if new_code
    rescue StandardError => ai_error
      Rails.logger.error "[Worker] AI rewrite failed for #{_worker_name}: #{ai_error.message}"
    end

    def save_new_version(new_code)
      @mutex.synchronize do
        checksum = Digest::SHA256.hexdigest(new_code)
        return if @current_version&.checksum == checksum

        next_version_number = (@worker_record.versions.maximum(:version_number) || 0) + 1
        version = @worker_record.versions.create!(
          version_number: next_version_number,
          code: new_code,
          checksum: checksum
        )
        @worker_record.update!(current_version_id: version.id)
        @current_code = new_code
        @current_version = version
      end
    end
  end
end
