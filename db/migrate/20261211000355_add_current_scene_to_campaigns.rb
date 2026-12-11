class AddCurrentSceneToCampaigns < ActiveRecord::Migration[8.1]
  def change
    # The scene the whole table is looking at right now (optional)
    add_reference :campaigns, :current_scene, foreign_key: { to_table: :scenes, on_delete: :nullify }
  end
end
