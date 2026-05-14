class Template < ApplicationRecord
  belongs_to :user

  enum :media_type, { text_only: 0, image: 1, video: 2, document: 3 }, default: :text_only

  mount_uploader :media_file, MediaUploader
  validates :name, :body, presence: true

  scope :public_templates, -> { where(is_public: true) }
  scope :mine, ->(user) { where(user: user) }
end
