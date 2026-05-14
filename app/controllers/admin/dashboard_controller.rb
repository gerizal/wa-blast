class Admin::DashboardController < ApplicationController
  before_action :require_admin!

  def index
    @total_users = User.count
    @total_campaigns = Campaign.count
    @total_sent = Campaign.sum(:sent_count)
    @recent_users = User.order(created_at: :desc).limit(10)
    @recent_campaigns = Campaign.includes(:user).order(created_at: :desc).limit(10)
  end
end
