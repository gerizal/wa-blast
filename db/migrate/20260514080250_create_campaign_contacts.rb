class CreateCampaignContacts < ActiveRecord::Migration[7.2]
  def change
    create_table :campaign_contacts do |t|
      t.references :campaign, null: false, foreign_key: true
      t.references :contact, null: false, foreign_key: true
      t.integer :status
      t.string :error_message
      t.datetime :sent_at

      t.timestamps
    end
  end
end
