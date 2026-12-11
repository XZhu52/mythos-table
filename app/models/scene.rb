# == Schema Information
#
# Table name: scenes
#
#  id          :bigint           not null, primary key
#  description :text
#  map_drawing :jsonb
#  map_url     :string
#  title       :string           not null
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#  campaign_id :bigint           not null
#
# Indexes
#
#  index_scenes_on_campaign_id  (campaign_id)
#
# Foreign Keys
#
#  fk_rails_...  (campaign_id => campaigns.id)
#
class Scene < ApplicationRecord
  include ImageUpload

  belongs_to :campaign

  # A map can be an uploaded file or a link (map_url). The upload wins if both exist.
  has_one_attached :map_upload
  validates_image_upload :map_upload

  has_many :clues, dependent: :destroy
  has_many :tokens, dependent: :destroy

  validates :title, presence: true, length: { maximum: 80 }

  scope :in_order, -> { order(:created_at) }

  def current?
    campaign.current_scene_id == id
  end
end
