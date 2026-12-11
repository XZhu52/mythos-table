# == Schema Information
#
# Table name: messages
#
#  id          :bigint           not null, primary key
#  body        :text             not null
#  kind        :string           default("speech"), not null
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#  campaign_id :bigint           not null
#  member_id   :bigint
#
# Indexes
#
#  index_messages_on_campaign_id                 (campaign_id)
#  index_messages_on_campaign_id_and_created_at  (campaign_id,created_at)
#  index_messages_on_member_id                   (member_id)
#
# Foreign Keys
#
#  fk_rails_...  (campaign_id => campaigns.id)
#  fk_rails_...  (member_id => members.id) ON DELETE => nullify
#
class Message < ApplicationRecord
  enum :kind, { speech: "speech", narration: "narration", roll: "roll", system: "system" }, prefix: true

  belongs_to :campaign
  # Optional, so the chat history survives when a player leaves
  belongs_to :member, optional: true

  has_one :dice_roll, dependent: :destroy

  validates :body, presence: true, length: { maximum: 2000 }
  validate :member_belongs_to_campaign

  scope :recent, ->(count = 60) { order(created_at: :desc).limit(count) }

  # Append each new chat line to every open chat panel in the campaign
  after_create_commit -> { broadcast_append_to campaign, :chat, target: "chat-messages" }

  # A line from the table itself, e.g. "Harvey Walters joined the table."
  def self.post_system(campaign, text)
    campaign.messages.create(kind: :system, body: text)
  end

  # The newest messages, oldest first, with everything the chat line needs
  def self.chat_history(campaign, count = 60)
    campaign.messages.includes(:dice_roll, member: [ :user, { avatar_attachment: :blob } ]).recent(count).reverse
  end

  def speaker_name
    if member.nil?
      "Someone who left"
    elsif member.keeper?
      "Keeper"
    else
      member.character_name
    end
  end

  private

  def member_belongs_to_campaign
    if member.present? && member.campaign_id != campaign_id
      errors.add(:member, "must be seated in this campaign")
    end
  end
end
