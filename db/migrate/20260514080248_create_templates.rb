class CreateTemplates < ActiveRecord::Migration[7.2]
  def change
    create_table :templates do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name
      t.text :body
      t.integer :media_type
      t.string :media_file
      t.boolean :is_public

      t.timestamps
    end
  end
end
