# == Schema Information
#
# Table name: campaigns
#
#  id               :bigint           not null, primary key
#  description      :text
#  invite_code      :string           not null
#  status           :string           default("planning"), not null
#  title            :string           not null
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  current_scene_id :bigint
#  keeper_id        :bigint           not null
#
# Indexes
#
#  index_campaigns_on_current_scene_id  (current_scene_id)
#  index_campaigns_on_invite_code       (invite_code) UNIQUE
#  index_campaigns_on_keeper_id         (keeper_id)
#
# Foreign Keys
#
#  fk_rails_...  (current_scene_id => scenes.id) ON DELETE => nullify
#  fk_rails_...  (keeper_id => users.id)
#
class Campaign < ApplicationRecord
  belongs_to :keeper
end
