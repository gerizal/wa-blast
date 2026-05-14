require "selenium-webdriver"
require "base64"

class WhatsappService
  PROFILE_BASE = Rails.root.join("storage", "wa_profiles")

  def initialize(user_id)
    @user_id = user_id
    @profile_dir = PROFILE_BASE.join(user_id.to_s)
    @driver = nil
  end

  def self.disconnect(user_id)
    # Signal the running job to stop by setting status
    session = WhatsappSession.find_by(user_id: user_id)
    session&.update(status: :disconnected)
  end

  def connect_and_get_qr
    FileUtils.mkdir_p(@profile_dir)
    options = chrome_options
    @driver = Selenium::WebDriver.for(:chrome, options: options)
    @driver.navigate.to("https://web.whatsapp.com")

    session = WhatsappSession.find_by!(user_id: @user_id)

    # Wait for QR code or main app
    60.times do
      break if session.reload.disconnected?

      if qr_element = find_qr_element
        qr_data = extract_qr_as_base64(qr_element)
        session.update!(qr_code: qr_data, status: :connecting)
      elsif logged_in?
        phone = extract_phone_number
        session.update!(status: :connected, phone_number: phone, qr_code: nil)
        keep_alive(session)
        break
      end
      sleep 2
    end
  rescue => e
    Rails.logger.error("WhatsApp connect error: #{e.message}")
    WhatsappSession.find_by(user_id: @user_id)&.update(status: :failed)
  ensure
    @driver&.quit
  end

  def send_message(phone_number, message, media_path: nil)
    options = chrome_options
    @driver = Selenium::WebDriver.for(:chrome, options: options)
    @driver.navigate.to("https://web.whatsapp.com")

    wait = Selenium::WebDriver::Wait.new(timeout: 30)

    # Wait for WhatsApp to load
    wait.until { logged_in? }

    # Navigate to chat via URL
    @driver.navigate.to("https://web.whatsapp.com/send?phone=#{phone_number}&text=#{CGI.escape(message)}")

    sleep 3

    if media_path.present?
      send_media(media_path)
    end

    # Click send button
    send_btn = wait.until {
      @driver.find_element(css: '[data-testid="send"], [data-icon="send"]')
    }
    send_btn.click
    sleep 2
    true
  rescue => e
    Rails.logger.error("WhatsApp send error for #{phone_number}: #{e.message}")
    false
  ensure
    @driver&.quit
  end

  private

  def chrome_options
    opts = Selenium::WebDriver::Chrome::Options.new
    opts.add_argument("--no-sandbox")
    opts.add_argument("--disable-dev-shm-usage")
    opts.add_argument("--disable-gpu")
    opts.add_argument("--headless=new")
    opts.add_argument("--window-size=1280,720")
    opts.add_argument("--user-data-dir=#{@profile_dir}")
    opts.add_argument("--disable-blink-features=AutomationControlled")
    opts.add_argument("--user-agent=Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36")
    opts
  end

  def find_qr_element
    @driver.find_element(css: 'canvas[aria-label="Scan this QR code to link a device!"], div[data-ref] canvas')
  rescue Selenium::WebDriver::Error::NoSuchElementError
    nil
  end

  def extract_qr_as_base64(canvas)
    @driver.execute_script("return arguments[0].toDataURL('image/png');", canvas)
  end

  def logged_in?
    @driver.find_element(css: '[data-testid="chat-list"], #pane-side, div[aria-label="Chat list"]')
    true
  rescue Selenium::WebDriver::Error::NoSuchElementError
    false
  end

  def extract_phone_number
    begin
      el = @driver.find_element(css: '[data-testid="profile-name"]')
      el.text
    rescue
      nil
    end
  end

  def keep_alive(session)
    # Stay open while connected
    300.times do
      break if session.reload.disconnected?
      sleep 2
    end
  end

  def send_media(media_path)
    attach_btn = @driver.find_element(css: '[data-testid="attach-clip"]')
    attach_btn.click
    sleep 1

    file_input = @driver.find_element(css: 'input[type="file"]')
    file_input.send_keys(media_path.to_s)
    sleep 2
  end
end
