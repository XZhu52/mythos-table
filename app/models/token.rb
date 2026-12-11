# == Schema Information
#
# Table name: tokens
#
#  id         :bigint           not null, primary key
#  x_percent  :decimal(5, 2)    not null
#  y_percent  :decimal(5, 2)    not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  member_id  :bigint           not null
#  scene_id   :bigint           not null
#
# Indexes
#
#  index_tokens_on_member_id               (member_id)
#  index_tokens_on_scene_id                (scene_id)
#  index_tokens_on_scene_id_and_member_id  (scene_id,member_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (member_id => members.id)
#  fk_rails_...  (scene_id => scenes.id)
#
class Token < ApplicationRecord
  belongs_to :scene
  belongs_to :member

  broadcasts_refreshes_to ->(token) { token.scene.campaign }

  validates :x_percent, :y_percent, presence: true, numericality: { in: 0..100 }
  validates :member_id, uniqueness: { scope: :scene_id, message: "already has a token on this scene" }
  validate :member_is_an_investigator_in_the_scenes_campaign

  private

  def member_is_an_investigator_in_the_scenes_campaign
    return if scene.nil? || member.nil?

    if scene.campaign_id != member.campaign_id
      errors.add(:member, "must belong to the same campaign as the scene")
    elsif !member.investigator?
      errors.add(:member, "must be an investigator")
    end
  end
end
