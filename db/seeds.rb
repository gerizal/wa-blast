# Admin user
admin = User.find_or_create_by(email: "admin@wablast.com") do |u|
  u.name = "Admin WaBlast"
  u.password = "admin123"
  u.password_confirmation = "admin123"
  u.role = :admin
end

puts "Admin: #{admin.email} / admin123"

# Sample templates
if Template.count.zero?
  admin.templates.create!(
    name: "Promo Ramadan",
    body: "Halo {nama}! 🌙\n\nRamadan Kareem! Dapatkan diskon special 30% untuk semua produk kami.\n\nBerlaku hingga akhir bulan. Order sekarang!",
    media_type: :text_only,
    is_public: true
  )

  admin.templates.create!(
    name: "Follow Up Customer",
    body: "Halo {nama}, kami ingin menanyakan pengalaman kamu dengan produk kami.\n\nApakah ada yang bisa kami bantu? 😊",
    media_type: :text_only,
    is_public: true
  )

  admin.templates.create!(
    name: "Broadcast Promo",
    body: "Selamat {nama}! 🎉\n\nKamu mendapatkan penawaran eksklusif hari ini.\nKunjungi toko kami sekarang!",
    media_type: :text_only,
    is_public: true
  )

  puts "3 sample templates created"
end
