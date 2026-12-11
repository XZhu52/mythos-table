json.extract! message, :id, :campaign_id, :member_id, :body, :kind, :created_at, :updated_at
json.url message_url(message, format: :json)
