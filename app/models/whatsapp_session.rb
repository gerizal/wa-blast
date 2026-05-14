class WhatsappSession < ApplicationRecord
  belongs_to :user

  enum :status, { disconnected: 0, connecting: 1, connected: 2, failed: 3 }, default: :disconnected
end
