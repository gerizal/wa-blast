class WaBlastJob < ApplicationJob
  queue_as :default

  def perform(campaign_id)
    campaign = Campaign.find(campaign_id)
    return unless campaign.running?

    template = campaign.template
    media_path = template.media_file.present? ? template.media_file.path : nil

    pending_contacts = campaign.campaign_contacts.pending.includes(:contact)

    pending_contacts.each do |cc|
      break if campaign.reload.paused? || campaign.reload.failed?

      phone = cc.contact.phone_number
      result = WhatsappService.send_message(
        campaign.user_id,
        phone,
        template.body,
        media_path: media_path,
        media_type: template.media_type
      )
      success = result["ok"] == true

      if success
        cc.update!(status: :sent, sent_at: Time.current)
        campaign.increment!(:sent_count)
      else
        cc.update!(status: :failed, error_message: "Gagal kirim")
        campaign.increment!(:failed_count)
      end

      # Broadcast update via ActionCable
      ActionCable.server.broadcast(
        "campaign_#{campaign.id}",
        {
          sent: campaign.reload.sent_count,
          failed: campaign.failed_count,
          total: campaign.total_count,
          progress: campaign.progress_percent
        }
      )

      sleep 3 # Delay antar pesan untuk menghindari ban
    end

    campaign.update!(status: :completed) if campaign.running?
  rescue => e
    Rails.logger.error("WaBlastJob error: #{e.message}")
    Campaign.find_by(id: campaign_id)&.update(status: :failed)
  end
end
