require "rails_helper"

describe ClueReveal do
  it "reveals clues only to investigators of the clue's campaign" do
    campaign, harvey = create_table(keeper: create_user("Alice"), players: [ create_user("Bob") ])
    other, stranger = create_table(keeper: create_user("Erin"), players: [ create_user("Dave") ])
    clue = campaign.scenes.create!(title: "Hotel Lobby").clues.create!(title: "Guest register", x_percent: 20, y_percent: 40)

    expect(ClueReveal.new(clue: clue, member: harvey)).to be_valid
    expect(ClueReveal.new(clue: clue, member: stranger)).not_to be_valid
    expect(ClueReveal.new(clue: clue, member: campaign.keeper_seat)).not_to be_valid
  end
end
