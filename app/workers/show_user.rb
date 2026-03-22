class ShowUser < BaseWorker
  worker_name "show_user"

  job_description "Retrieves a single user account by ID for display purposes."

  input_contract do
    requires :id, type: :integer
  end

  output_contract do
    requires :user, type: User
  end

  initial_code <<~RUBY
    User.find(input[:id])
  RUBY
end
