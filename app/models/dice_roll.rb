# == Schema Information
#
# Table name: dice_rolls
#
#  id           :bigint           not null, primary key
#  breakdown    :string
#  expression   :string           not null
#  outcome      :string
#  skill_name   :string
#  target_value :integer
#  total        :integer          not null
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  message_id   :bigint           not null
#
# Indexes
#
#  index_dice_rolls_on_message_id  (message_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (message_id => messages.id)
#
class DiceRoll < ApplicationRecord
  belongs_to :message
end
