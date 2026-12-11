# == Schema Information
#
# Table name: members
#
#  id             :bigint           not null, primary key
#  age            :integer
#  app            :integer
#  bio            :text
#  character_name :string           not null
#  con            :integer
#  dex            :integer
#  edu            :integer
#  hp             :integer
#  hp_max         :integer
#  int            :integer
#  luck           :integer
#  mp             :integer
#  occupation     :string
#  pow            :integer
#  role           :string           default("investigator"), not null
#  san            :integer
#  siz            :integer
#  str            :integer
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#  campaign_id    :bigint           not null
#  user_id        :bigint           not null
#
# Indexes
#
#  index_members_on_campaign_id              (campaign_id)
#  index_members_on_campaign_id_and_user_id  (campaign_id,user_id) UNIQUE
#  index_members_on_user_id                  (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (campaign_id => campaigns.id)
#  fk_rails_...  (user_id => users.id)
#
class Member < ApplicationRecord
  belongs_to :campaign
  belongs_to :user
end
