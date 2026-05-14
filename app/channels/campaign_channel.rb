class CampaignChannel < ApplicationCable::Channel
  def subscribed
    campaign = Campaign.find_by(id: params[:campaign_id])
    if campaign&.user_id == current_user.id
      stream_from "campaign_#{params[:campaign_id]}"
    else
      reject
    end
  end

  def unsubscribed
  end
end
