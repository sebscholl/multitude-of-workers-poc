class DeleteUser < BaseWorker
  worker_name "delete_user"

  job_description "Handles user account deletion. Removes the user record permanently."

  input_contract do
    requires :id, type: :integer
  end

  output_contract do
    requires :user, type: User
  end

  initial_code <<~RUBY
    user = User.find(input[:id])
    user.destroy!
    user
  RUBY
end
