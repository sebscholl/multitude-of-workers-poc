class WorkerRecord < ApplicationRecord
  has_many :versions, class_name: "WorkerVersion", dependent: :destroy
  has_many :error_reports, class_name: "WorkerErrorReport", dependent: :destroy
  has_many :messages, class_name: "WorkerMessage", dependent: :destroy
  belongs_to :current_version, class_name: "WorkerVersion", optional: true

  validates :worker_class_name, presence: true, uniqueness: true
end
