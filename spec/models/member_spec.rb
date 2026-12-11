require "rails_helper"

describe Member do
  it "allows one seat per user per campaign" do
    bob = create_user("Bob")
    campaign, = create_table(keeper: create_user("Alice"), players: [ bob ])
    second_seat = campaign.members.build(user: bob, character_name: "Edith Marsh")

    expect(second_seat).not_to be_valid
  end

  it "works out HP, MP, and SAN from the characteristics" do
    campaign, harvey = create_table(keeper: create_user("Alice"), players: [ create_user("Bob") ])
    harvey.update!(con: 60, siz: 65, pow: 55)

    expect([ harvey.hp_max, harvey.hp, harvey.mp, harvey.san ]).to eq([ 12, 12, 11, 55 ])
  end

  it "keeps HP at or below max HP" do
    campaign, harvey = create_table(keeper: create_user("Alice"), players: [ create_user("Bob") ])
    harvey.hp_max = 10
    harvey.hp = 11

    expect(harvey).not_to be_valid
  end
end
