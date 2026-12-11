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
  belongs_to :scene
end
