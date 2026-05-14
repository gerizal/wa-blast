class CampaignContact < ApplicationRecord
  belongs_to :campaign
  belongs_to :contact

  enum :status, { pending: 0, sent: 1, failed: 2 }, default: :pending
end
