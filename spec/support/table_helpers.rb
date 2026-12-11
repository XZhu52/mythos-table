# Small builders for a campaign table, shared by the specs
module TableHelpers
  def create_user(name)
    User.create!(display_name: name, email: "#{name.downcase}@example.com", password: "password")
  end

  # A campaign run by keeper, with one investigator seat per player
  def create_table(keeper:, players: [])
    campaign = Campaign.create!(title: "The Lantern Street Affair", keeper: keeper)
    seats = players.map { |player| campaign.members.create!(user: player, character_name: "#{player.display_name}'s investigator") }
    [ campaign, *seats ]
  end
end

RSpec.configure do |config|
  config.include TableHelpers
  config.include Devise::Test::IntegrationHelpers, type: :feature
end
