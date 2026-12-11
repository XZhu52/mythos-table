require "rails_helper"

describe MemberPolicy do
  it "lets players edit their own character and the Keeper edit any investigator" do
    alice, bob, carol = create_user("Alice"), create_user("Bob"), create_user("Carol")
    campaign, harvey, rose = create_table(keeper: alice, players: [ bob, carol ])

    expect(MemberPolicy.new(harvey, user: bob).apply(:update?)).to be(true)
    expect(MemberPolicy.new(harvey, user: alice).apply(:update?)).to be(true)
    expect(MemberPolicy.new(harvey, user: carol).apply(:update?)).to be(false)
  end

  it "lets a player leave or be removed, but never removes the Keeper's seat" do
    alice, bob, carol = create_user("Alice"), create_user("Bob"), create_user("Carol")
    campaign, harvey, rose = create_table(keeper: alice, players: [ bob, carol ])

    expect(MemberPolicy.new(harvey, user: bob).apply(:destroy?)).to be(true)
    expect(MemberPolicy.new(harvey, user: alice).apply(:destroy?)).to be(true)
    expect(MemberPolicy.new(harvey, user: carol).apply(:destroy?)).to be(false)
    expect(MemberPolicy.new(campaign.keeper_seat, user: alice).apply(:destroy?)).to be(false)
  end
end
