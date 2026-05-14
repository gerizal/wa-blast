class CreateWhatsappSessions < ActiveRecord::Migration[7.2]
  def change
    create_table :whatsapp_sessions do |t|
      t.references :user, null: false, foreign_key: true
      t.integer :status
      t.text :qr_code
      t.string :session_token
      t.string :phone_number

      t.timestamps
    end
  end
end
