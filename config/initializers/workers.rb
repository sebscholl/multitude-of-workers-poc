Rails.application.config.after_initialize do
  if ActiveRecord::Base.connection.table_exists?("worker_records")
    [CreateUser, ShowUser, UpdateUser, DeleteUser].each(&:register!)
  end
end

Rails.application.config.to_prepare do
  if ActiveRecord::Base.connection.table_exists?("worker_records")
    [CreateUser, ShowUser, UpdateUser, DeleteUser].each(&:register!)
  end
end
