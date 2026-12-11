class CreateDiceRolls < ActiveRecord::Migration[8.1]
  def change
    create_table :dice_rolls do |t|
      t.references :message, null: false, foreign_key: true, index: { unique: true }
      t.string :expression, null: false
      t.string :skill_name
      t.integer :target_value
      t.integer :total, null: false
      t.string :breakdown
      t.string :outcome

      t.timestamps
    end
  end
end
