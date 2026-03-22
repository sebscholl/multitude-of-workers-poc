class UpdateUser < BaseWorker
  worker_name "update_user"

  job_description "Handles updates to an existing user's profile information. Applies partial updates — only provided fields are changed."

  input_contract do
    requires :id, type: :integer
    optional :name, type: :string
    optional :bio, type: :string
    optional :description, type: :string
    optional :birthday, type: :string
  end

  output_contract do
    requires :user, type: User
  end

  initial_code <<~RUBY
    user = User.find(input[:id])
    attrs = input.except(:id).compact
    user.update!(attrs)
    user
  RUBY
end
