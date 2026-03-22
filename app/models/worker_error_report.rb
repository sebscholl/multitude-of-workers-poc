class WorkerErrorReport < ApplicationRecord
  belongs_to :worker_record
  belongs_to :worker_version
end
