require "rails_helper"

describe CampaignPolicy do
  it "lets anyone seated at the table see it, and only the Keeper change it" do
    alice, bob, erin = create_user("Alice"), create_user("Bob"), create_user("Erin")
    campaign, = create_table(keeper: alice, players: [ bob ])

    expect(CampaignPolicy.new(campaign, user: alice).apply(:show?)).to be(true)
    expect(CampaignPolicy.new(campaign, user: bob).apply(:show?)).to be(true)
    expect(CampaignPolicy.new(campaign, user: erin).apply(:show?)).to be(false)

    expect(CampaignPolicy.new(campaign, user: alice).apply(:update?)).to be(true)
    expect(CampaignPolicy.new(campaign, user: bob).apply(:update?)).to be(false)
    expect(CampaignPolicy.new(campaign, user: bob).apply(:destroy?)).to be(false)
  end
end
