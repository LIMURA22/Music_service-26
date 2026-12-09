class AudioFileUploader < CarrierWave::Uploader::Base
  storage :file

  def store_dir
    "uploads/#{model.class.to_s.underscore}/#{mounted_as}/#{model.id}"
  end

  def extension_allowlist
    %w[mp3 wav ogg m4a]
  end

  def content_type_allowlist
    %r{\Aaudio/}
  end

  def size_range
    (1.byte)..(20.megabytes)
  end
end
