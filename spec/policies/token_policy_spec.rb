require "rails_helper"

describe TokenPolicy do
  it "lets players move their own token and the Keeper move anyone's" do
    alice, bob, carol = create_user("Alice"), create_user("Bob"), create_user("Carol")
    campaign, harvey, rose = create_table(keeper: alice, players: [ bob, carol ])
    token = Token.new(scene: campaign.scenes.create!(title: "Power Plant"), member: harvey)

    expect(TokenPolicy.new(token, user: bob).apply(:create?)).to be(true)
    expect(TokenPolicy.new(token, user: alice).apply(:create?)).to be(true)
    expect(TokenPolicy.new(token, user: carol).apply(:create?)).to be(false)
  end
end
