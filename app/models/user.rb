class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  enum :role, { user: 0, admin: 1 }, default: :user

  has_one :whatsapp_session, dependent: :destroy
  has_many :contacts, dependent: :destroy
  has_many :templates, dependent: :destroy
  has_many :campaigns, dependent: :destroy

  validates :name, presence: true
end
