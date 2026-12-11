# == Schema Information
#
# Table name: clue_reveals
#
#  id         :bigint           not null, primary key
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  clue_id    :bigint           not null
#  member_id  :bigint           not null
#
# Indexes
#
#  index_clue_reveals_on_clue_id                (clue_id)
#  index_clue_reveals_on_clue_id_and_member_id  (clue_id,member_id) UNIQUE
#  index_clue_reveals_on_member_id              (member_id)
#
# Foreign Keys
#
#  fk_rails_...  (clue_id => clues.id)
#  fk_rails_...  (member_id => members.id)
#
class ClueReveal < ApplicationRecord
  belongs_to :clue
  belongs_to :member

  broadcasts_refreshes_to ->(reveal) { reveal.clue.scene.campaign }

  validates :clue_id, uniqueness: { scope: :member_id, message: "is already revealed to this member" }
  validate :member_is_an_investigator_in_the_clues_campaign

  private

  # The Keeper already sees every clue, so reveals are only for investigators of this campaign
  def member_is_an_investigator_in_the_clues_campaign
    return if clue.nil? || member.nil?

    if member.campaign_id != clue.scene.campaign_id
      errors.add(:member, "must belong to the same campaign as the clue")
    elsif !member.investigator?
      errors.add(:member, "must be an investigator (the keeper already sees every clue)")
    end
  end
end
