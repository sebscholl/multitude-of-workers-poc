class CreateUser < BaseWorker
  worker_name "create_user"

  job_description "Handles new user account registration. Receives profile information and persists a new user record."

  input_contract do
    requires :name, type: :string
    optional :bio, type: :string
    optional :description, type: :string
    optional :birthday, type: :string
  end

  output_contract do
    requires :user, type: User
  end

  initial_code <<~RUBY
    User.create!(
      name: input[:name],
      bio: input[:bio],
      description: input[:description],
      birthday: input[:birthday]
    )
  RUBY
end
