class CampaignsController < ApplicationController
  before_action :set_campaign, only: [:show, :edit, :update, :destroy, :start, :pause, :resume]

  def index
    @campaigns = current_user.campaigns.includes(:template).order(created_at: :desc).page(params[:page]).per(10)
  end

  def new
    @campaign = current_user.campaigns.build
    @templates = available_templates
    @contacts = current_user.contacts.order(:name)
  end

  def create
    @campaign = current_user.campaigns.build(campaign_params)
    @campaign.total_count = params[:contact_ids]&.length || 0
    if @campaign.save
      if params[:contact_ids].present?
        params[:contact_ids].each do |cid|
          @campaign.campaign_contacts.create(contact_id: cid)
        end
      end
      redirect_to @campaign, notice: "Campaign berhasil dibuat."
    else
      @templates = available_templates
      @contacts = current_user.contacts.order(:name)
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @campaign_contacts = @campaign.campaign_contacts.includes(:contact).page(params[:page]).per(20)
  end

  def edit
    @templates = available_templates
    @contacts = current_user.contacts.order(:name)
    @selected_contact_ids = @campaign.campaign_contacts.pluck(:contact_id)
  end

  def update
    if @campaign.update(campaign_params)
      @campaign.campaign_contacts.destroy_all
      if params[:contact_ids].present?
        params[:contact_ids].each do |cid|
          @campaign.campaign_contacts.create(contact_id: cid)
        end
        @campaign.update_column(:total_count, params[:contact_ids].length)
      end
      redirect_to @campaign, notice: "Campaign diperbarui."
    else
      @templates = available_templates
      @contacts = current_user.contacts.order(:name)
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @campaign.destroy
    redirect_to campaigns_path, notice: "Campaign dihapus."
  end

  def start
    if @campaign.draft? || @campaign.paused?
      WaBlastJob.perform_later(@campaign.id)
      @campaign.update!(status: :running)
      redirect_to @campaign, notice: "Blast dimulai!"
    else
      redirect_to @campaign, alert: "Campaign tidak bisa dijalankan."
    end
  end

  def pause
    @campaign.update!(status: :paused)
    redirect_to @campaign, notice: "Campaign dijeda."
  end

  def resume
    if @campaign.paused?
      WaBlastJob.perform_later(@campaign.id)
      @campaign.update!(status: :running)
      redirect_to @campaign, notice: "Campaign dilanjutkan."
    end
  end

  private

  def available_templates
    Template.includes(:user).where(user: current_user).or(Template.where(is_public: true)).order(:name)
  end

  def set_campaign
    @campaign = current_user.campaigns.find(params[:id])
  end

  def campaign_params
    params.require(:campaign).permit(:name, :template_id, :scheduled_at)
  end
end
