class MediaUploader < CarrierWave::Uploader::Base
  storage :file

  def store_dir
    "uploads/#{model.class.to_s.underscore}/#{mounted_as}/#{model.id}"
  end

  def extension_allowlist
    %w[jpg jpeg gif png mp4 mov avi pdf doc docx]
  end

  def size_range
    1..50.megabytes
  end
end
