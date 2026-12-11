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
  belongs_to :campaign
  belongs_to :member
end
