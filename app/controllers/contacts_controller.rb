class ContactsController < ApplicationController
  before_action :set_contact, only: [:show, :edit, :update, :destroy]

  def index
    @contacts = current_user.contacts.order(created_at: :desc)
    @contacts = @contacts.where("name LIKE ? OR phone_number LIKE ?", "%#{params[:q]}%", "%#{params[:q]}%") if params[:q].present?
    @contacts = @contacts.page(params[:page]).per(20)
  end

  def new
    @contact = current_user.contacts.build
  end

  def create
    @contact = current_user.contacts.build(contact_params)
    if @contact.save
      redirect_to contacts_path, notice: "Kontak berhasil ditambahkan."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @contact.update(contact_params)
      redirect_to contacts_path, notice: "Kontak berhasil diperbarui."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @contact.destroy
    redirect_to contacts_path, notice: "Kontak dihapus."
  end

  def import_csv
    file = params[:file]
    if file.nil?
      return redirect_to contacts_path, alert: "Pilih file CSV terlebih dahulu."
    end

    imported = 0
    CSV.foreach(file.path, headers: true) do |row|
      phone = row["phone"] || row["phone_number"] || row["no_hp"] || row["nomor"]
      name  = row["name"] || row["nama"] || phone
      next if phone.blank?

      phone = normalize_phone(phone.to_s.strip)
      current_user.contacts.find_or_create_by(phone_number: phone) do |c|
        c.name = name.to_s.strip
      end
      imported += 1
    end

    redirect_to contacts_path, notice: "#{imported} kontak berhasil diimport."
  rescue => e
    redirect_to contacts_path, alert: "Gagal import: #{e.message}"
  end

  private

  def set_contact
    @contact = current_user.contacts.find(params[:id])
  end

  def contact_params
    params.require(:contact).permit(:name, :phone_number)
  end

  def normalize_phone(phone)
    phone = phone.gsub(/\D/, "")
    phone = "62#{phone[1..]}" if phone.start_with?("0")
    phone = "62#{phone}" unless phone.start_with?("62")
    phone
  end
end
