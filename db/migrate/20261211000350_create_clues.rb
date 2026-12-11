class CreateClues < ActiveRecord::Migration[8.1]
  def change
    create_table :clues do |t|
      t.references :scene, null: false, foreign_key: true
      t.string :title, null: false
      t.text :description
      t.string :image_url
      t.decimal :x_percent, precision: 5, scale: 2, null: false, default: 50
      t.decimal :y_percent, precision: 5, scale: 2, null: false, default: 50

      t.timestamps
    end
  end
end
