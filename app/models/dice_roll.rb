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
  OUTCOMES = {
    "critical" => "Critical Success",
    "extreme" => "Extreme Success",
    "hard" => "Hard Success",
    "regular" => "Regular Success",
    "failure" => "Failure",
    "fumble" => "Fumble"
  }

  belongs_to :message

  validates :expression, :total, presence: true
  validates :message_id, uniqueness: true
  validates :outcome, inclusion: { in: OUTCOMES.keys }, allow_nil: true

  def outcome_label
    OUTCOMES[outcome]
  end

  def success?
    %w[ critical extreme hard regular ].include?(outcome)
  end
end
