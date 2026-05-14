class DashboardController < ApplicationController
  def index
    @campaigns = current_user.campaigns.order(created_at: :desc).limit(5)
    @total_contacts = current_user.contacts.count
    @total_campaigns = current_user.campaigns.count
    @total_sent = current_user.campaigns.sum(:sent_count)
    @whatsapp_session = current_user.whatsapp_session
  end
end
