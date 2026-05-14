class Admin::CampaignsController < ApplicationController
  before_action :require_admin!

  def index
    @campaigns = Campaign.includes(:user, :template).order(created_at: :desc).page(params[:page]).per(20)
  end

  def show
    @campaign = Campaign.includes(campaign_contacts: :contact).find(params[:id])
  end
end
