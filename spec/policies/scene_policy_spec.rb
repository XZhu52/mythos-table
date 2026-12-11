require "rails_helper"

describe ScenePolicy do
  it "lets players look at a scene, but only the Keeper edit it or move the table" do
    alice, bob, erin = create_user("Alice"), create_user("Bob"), create_user("Erin")
    campaign, = create_table(keeper: alice, players: [ bob ])
    scene = campaign.scenes.create!(title: "Tea House")

    expect(ScenePolicy.new(scene, user: bob).apply(:show?)).to be(true)
    expect(ScenePolicy.new(scene, user: erin).apply(:show?)).to be(false)

    %i[ update? make_current? map_editor? map_drawing? destroy? ].each do |rule|
      expect(ScenePolicy.new(scene, user: alice).apply(rule)).to be(true)
      expect(ScenePolicy.new(scene, user: bob).apply(rule)).to be(false)
    end
  end
end
