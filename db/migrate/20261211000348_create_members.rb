class CreateMembers < ActiveRecord::Migration[8.1]
  def change
    create_table :members do |t|
      t.references :campaign, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :character_name, null: false
      t.string :role, null: false, default: "investigator"
      t.string :occupation
      t.integer :age
      t.text :bio
      t.integer :san
      t.integer :hp
      t.integer :hp_max
      t.integer :mp
      t.integer :luck
      t.integer :str
      t.integer :con
      t.integer :siz
      t.integer :dex
      t.integer :app
      t.integer :int
      t.integer :pow
      t.integer :edu

      t.timestamps
    end

    # One seat per user per campaign
    add_index :members, [ :campaign_id, :user_id ], unique: true
  end
end
