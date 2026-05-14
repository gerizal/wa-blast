class Campaign < ApplicationRecord
  belongs_to :user
  belongs_to :template

  has_many :campaign_contacts, dependent: :destroy
  has_many :contacts, through: :campaign_contacts

  enum :status, { draft: 0, running: 1, paused: 2, completed: 3, failed: 4 }, default: :draft

  validates :name, presence: true

  def progress_percent
    return 0 if total_count.to_i.zero?
    ((sent_count.to_i + failed_count.to_i) * 100.0 / total_count).round
  end
end
