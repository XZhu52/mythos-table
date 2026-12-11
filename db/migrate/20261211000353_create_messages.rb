class CreateMessages < ActiveRecord::Migration[8.1]
  def change
    create_table :messages do |t|
      t.references :campaign, null: false, foreign_key: true
      # Optional, so the chat history survives when a player leaves
      t.references :member, foreign_key: { on_delete: :nullify }
      t.text :body, null: false
      t.string :kind, null: false, default: "speech"

      t.timestamps
    end

    add_index :messages, [ :campaign_id, :created_at ]
  end
end
