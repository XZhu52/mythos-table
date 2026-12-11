class CreateScenes < ActiveRecord::Migration[8.1]
  def change
    create_table :scenes do |t|
      t.references :campaign, null: false, foreign_key: true
      t.string :title, null: false
      t.text :description
      t.string :map_url
      t.jsonb :map_drawing

      t.timestamps
    end
  end
end
