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
end
