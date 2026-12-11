# == Schema Information
#
# Table name: clues
#
#  id          :bigint           not null, primary key
#  description :text
#  image_url   :string
#  title       :string           not null
#  x_percent   :decimal(5, 2)    default(50.0), not null
#  y_percent   :decimal(5, 2)    default(50.0), not null
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#  scene_id    :bigint           not null
#
# Indexes
#
#  index_clues_on_scene_id  (scene_id)
#
# Foreign Keys
#
#  fk_rails_...  (scene_id => scenes.id)
#
class Clue < ApplicationRecord
  include ImageUpload

  belongs_to :scene

  # A handout image can be an uploaded file or a link (image_url). The upload wins if both exist.
  has_image_upload :image_upload

  has_many :clue_reveals, dependent: :destroy
  has_many :revealed_to_members, through: :clue_reveals, source: :member

  broadcasts_refreshes_to ->(clue) { clue.scene.campaign }

  validates :title, presence: true, length: { maximum: 120 }
  validates :x_percent, :y_percent, presence: true, numericality: { in: 0..100 }

  delegate :campaign, to: :scene

  def revealed_to?(member)
    clue_reveals.any? { |reveal| reveal.member_id == member.id }
  end

  def hidden_from_everyone?
    clue_reveals.empty?
  end

  # Make exactly these investigators the ones who can see this clue
  def reveal_only_to(member_ids)
    current_ids = clue_reveals.pluck(:member_id)

    (member_ids - current_ids).each { |member_id| clue_reveals.create!(member_id: member_id) }
    clue_reveals.where(member_id: current_ids - member_ids).destroy_all
  end
end
