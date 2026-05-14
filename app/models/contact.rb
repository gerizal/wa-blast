class Contact < ApplicationRecord
  belongs_to :user

  has_many :campaign_contacts, dependent: :destroy

  validates :phone_number, presence: true
  validates :phone_number, uniqueness: { scope: :user_id }
end
