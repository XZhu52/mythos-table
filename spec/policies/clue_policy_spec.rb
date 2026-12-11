require "rails_helper"

describe CluePolicy do
  it "only lets the Keeper edit a clue or decide who sees it" do
    alice, bob = create_user("Alice"), create_user("Bob")
    campaign, = create_table(keeper: alice, players: [ bob ])
    clue = campaign.scenes.create!(title: "Hotel Lobby").clues.create!(title: "Guest register", x_percent: 20, y_percent: 40)

    expect(CluePolicy.new(clue, user: alice).apply(:reveal?)).to be(true)
    expect(CluePolicy.new(clue, user: bob).apply(:reveal?)).to be(false)
    expect(CluePolicy.new(clue, user: bob).apply(:update?)).to be(false)
  end
end
