class CreateCampaigns < ActiveRecord::Migration[8.1]
  def change
    create_table :campaigns do |t|
      t.string :title, null: false
      t.text :description
      t.string :status, null: false, default: "planning"
      t.string :invite_code, null: false, index: { unique: true }
      t.references :keeper, null: false, foreign_key: { to_table: :users }

      t.timestamps
    end
  end
end
