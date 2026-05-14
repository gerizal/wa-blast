class CreateCampaigns < ActiveRecord::Migration[7.2]
  def change
    create_table :campaigns do |t|
      t.references :user, null: false, foreign_key: true
      t.references :template, null: false, foreign_key: true
      t.string :name
      t.integer :status
      t.integer :total_count
      t.integer :sent_count
      t.integer :failed_count
      t.integer :delivered_count
      t.datetime :scheduled_at

      t.timestamps
    end
  end
end
