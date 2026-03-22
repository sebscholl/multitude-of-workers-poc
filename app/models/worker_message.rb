class WorkerMessage < ApplicationRecord
  belongs_to :worker_record

  scope :pending, -> { where(status: "pending") }
  scope :processed, -> { where(status: "processed") }
end
