require "net/http"
require "json"

class WhatsappService
  WA_SERVICE_URL = ENV.fetch("WA_SERVICE_URL", "http://localhost:3001")

  def self.connect(user_id)
    post("/api/connect/#{user_id}")
  end

  def self.status(user_id)
    get("/api/status/#{user_id}")
  end

  def self.disconnect(user_id)
    delete("/api/disconnect/#{user_id}")
  end

  def self.send_message(user_id, phone, message, media_path: nil, media_type: nil)
    payload = { user_id: user_id, phone: phone, message: message }
    payload[:media_path] = media_path if media_path.present?
    payload[:media_type] = media_type if media_type.present?
    post("/api/send", payload)
  end

  private

  def self.get(path)
    uri = URI("#{WA_SERVICE_URL}#{path}")
    res = Net::HTTP.get_response(uri)
    JSON.parse(res.body)
  rescue => e
    Rails.logger.error("WA Service GET #{path} error: #{e.message}")
    { "status" => "failed", "error" => e.message }
  end

  def self.post(path, body = {})
    uri = URI("#{WA_SERVICE_URL}#{path}")
    http = Net::HTTP.new(uri.host, uri.port)
    http.open_timeout = 5
    http.read_timeout = 10
    req = Net::HTTP::Post.new(uri, "Content-Type" => "application/json")
    req.body = body.to_json
    res = http.request(req)
    JSON.parse(res.body)
  rescue => e
    Rails.logger.error("WA Service POST #{path} error: #{e.message}")
    { "ok" => false, "error" => e.message }
  end

  def self.delete(path)
    uri = URI("#{WA_SERVICE_URL}#{path}")
    http = Net::HTTP.new(uri.host, uri.port)
    req = Net::HTTP::Delete.new(uri)
    res = http.request(req)
    JSON.parse(res.body)
  rescue => e
    Rails.logger.error("WA Service DELETE #{path} error: #{e.message}")
    { "ok" => false, "error" => e.message }
  end
end
