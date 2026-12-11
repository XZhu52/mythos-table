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
end
