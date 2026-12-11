# Shared rules for uploaded pictures (portraits, maps, clue handouts)
#
#   has_image_upload :avatar
#
# attaches the picture, checks its type and size, and adds a remove_avatar
# checkbox attribute that deletes the picture when the form is saved with it ticked.
module ImageUpload
  extend ActiveSupport::Concern

  ALLOWED_TYPES = %w[ image/png image/jpeg image/gif image/webp ]
  MAX_BYTES = 5.megabytes

  class_methods do
    def has_image_upload(name)
      has_one_attached name

      attribute :"remove_#{name}", :boolean, default: false

      validate do
        attached = public_send(name)

        if attached.attached?
          if ALLOWED_TYPES.exclude?(attached.blob.content_type)
            errors.add(name, "must be a PNG, JPEG, GIF, or WebP image")
          elsif attached.blob.byte_size > MAX_BYTES
            errors.add(name, "must be smaller than 5 MB")
          end
        end
      end

      after_save do
        if public_send(:"remove_#{name}")
          public_send(name).purge_later
          public_send(:"remove_#{name}=", false)
        end
      end
    end
  end
end
