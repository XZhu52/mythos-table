json.extract! member, :id, :campaign_id, :user_id, :character_name, :role, :occupation, :age, :bio, :san, :hp, :hp_max, :mp, :luck, :str, :con, :siz, :dex, :app, :int, :pow, :edu, :created_at, :updated_at
json.url member_url(member, format: :json)
