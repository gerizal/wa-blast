class WhatsappSessionsController < ApplicationController
  def show
    @session = current_user.whatsapp_session || current_user.build_whatsapp_session
  end

  def create
    session = current_user.whatsapp_session || current_user.build_whatsapp_session
    session.update!(status: :connecting, qr_code: nil)
    WhatsappService.connect(current_user.id)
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
    # Ambil status langsung dari Node.js WA service
    data = WhatsappService.status(current_user.id)

    ws = current_user.whatsapp_session || current_user.build_whatsapp_session(status: :connecting)

    if data["status"] == "connected" && !ws.connected?
      ws.update!(status: :connected, qr_code: nil)
    elsif data["status"] == "connecting" && data["qr_code"].present?
      ws.update!(qr_code: data["qr_code"])
    elsif data["status"] == "failed"
      ws.update!(status: :failed)
    end

    render json: { status: data["status"], qr_code: data["qr_code"] }
  end
end
