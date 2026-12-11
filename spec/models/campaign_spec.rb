require "rails_helper"

describe Campaign do
  it "gives the Keeper a seat and an invite code when it's created" do
    keeper = create_user("Alice")
    campaign = Campaign.create!(title: "Fog over the Harbor", keeper: keeper)

    expect(campaign.invite_code).to match(/\A[A-Z2-9]{6}\z/)
    expect(campaign.keeper_seat.user).to eq(keeper)
    expect(campaign.keeper_seat).to be_keeper
  end

  it "won't hand the campaign to a different Keeper" do
    campaign, = create_table(keeper: create_user("Alice"))
    campaign.keeper = create_user("Bob")

    expect(campaign).not_to be_valid
    expect(campaign.errors[:keeper]).to be_present
  end

  it "only shows a current scene from its own campaign" do
    campaign, = create_table(keeper: create_user("Alice"))
    other, = create_table(keeper: create_user("Erin"))
    campaign.current_scene = other.scenes.create!(title: "Lighthouse")

    expect(campaign).not_to be_valid
  end
end
