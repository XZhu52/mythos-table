module ApplicationHelper
  # Picture for a record: the uploaded file if there is one, otherwise the pasted link
  def picture_src(attached, fallback_url = nil)
    attached.attached? ? url_for(attached) : fallback_url.presence
  end

  # Round portrait: the uploaded picture, or the first letter of the name
  def avatar_for(member, size = nil)
    css = [ "avatar", size ].compact.join(" ")
    name = member&.display_name || "?"

    if member&.avatar&.attached?
      image_tag member.avatar, class: css, alt: name
    else
      tag.span name.first.upcase, class: css, title: name
    end
  end
end
