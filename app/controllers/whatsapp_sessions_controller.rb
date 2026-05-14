class WhatsappSessionsController < ApplicationController
  def show
    @session = current_user.whatsapp_session || current_user.build_whatsapp_session
  end

  def create
    # Bersihkan Chrome profile lama supaya QR fresh
    profile_dir = Rails.root.join("storage", "wa_profiles", current_user.id.to_s)
    FileUtils.rm_rf(profile_dir) if profile_dir.exist?

    session = current_user.whatsapp_session || current_user.build_whatsapp_session
    session.update!(status: :connecting, qr_code: nil)
    WhatsappConnectJob.perform_later(current_user.id)
    redirect_to whatsapp_session_path, notice: "Menghubungkan WhatsApp..."
  end

  def destroy
    ws = current_user.whatsapp_session
    if ws
      WhatsappService.disconnect(current_user.id)
      ws.update!(status: :disconnected, qr_code: nil, phone_number: nil, session_token: nil)
    end
    redirect_to whatsapp_session_path, notice: "WhatsApp terputus."
  end

  def refresh_qr
    ws = current_user.whatsapp_session&.reload
    if ws&.connecting?
      render json: { qr_code: ws.qr_code, status: ws.status }
    elsif ws&.connected?
      render json: { status: "connected" }
    else
      render json: { status: ws&.status || "disconnected" }
    end
  end
end
