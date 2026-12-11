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
  belongs_to :campaign
end
