json.extract! campaign, :id, :title, :description, :status, :invite_code, :keeper_id, :created_at, :updated_at
json.url campaign_url(campaign, format: :json)
