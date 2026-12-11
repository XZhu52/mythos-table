class CreateTokens < ActiveRecord::Migration[8.1]
  def change
    create_table :tokens do |t|
      t.references :scene, null: false, foreign_key: true
      t.references :member, null: false, foreign_key: true
      t.decimal :x_percent, precision: 5, scale: 2, null: false
      t.decimal :y_percent, precision: 5, scale: 2, null: false

      t.timestamps
    end

    # One token per investigator per scene
    add_index :tokens, [ :scene_id, :member_id ], unique: true
  end
end
