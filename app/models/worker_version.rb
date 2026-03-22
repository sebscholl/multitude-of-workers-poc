class WorkerVersion < ApplicationRecord
  belongs_to :worker_record

  validates :version_number, presence: true, uniqueness: { scope: :worker_record_id }
  validates :code, presence: true
  validates :checksum, presence: true
end
