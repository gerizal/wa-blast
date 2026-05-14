class WhatsappConnectJob < ApplicationJob
  queue_as :default

  def perform(user_id)
    service = WhatsappService.new(user_id)
    service.connect_and_get_qr
  end
end
