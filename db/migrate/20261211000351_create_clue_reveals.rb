class CreateClueReveals < ActiveRecord::Migration[8.1]
  def change
    create_table :clue_reveals do |t|
      t.references :clue, null: false, foreign_key: true
      t.references :member, null: false, foreign_key: true

      t.timestamps
    end

    # A clue is revealed to a member at most once
    add_index :clue_reveals, [ :clue_id, :member_id ], unique: true
  end
end
