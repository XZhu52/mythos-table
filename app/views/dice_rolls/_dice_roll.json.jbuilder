json.extract! dice_roll, :id, :message_id, :expression, :skill_name, :target_value, :total, :breakdown, :outcome, :created_at, :updated_at
json.url dice_roll_url(dice_roll, format: :json)
