require "rails_helper"

describe "Authorization" do
  let(:alice) { create_user("Alice") }
  let(:bob) { create_user("Bob") }
  let(:erin) { create_user("Erin") }
  let!(:table) { create_table(keeper: alice, players: [ bob ]) }
  let(:campaign) { table.first }
  let(:scene) { campaign.scenes.create!(title: "Power Plant") }
  let(:clue) { scene.clues.create!(title: "Sealed basement door", x_percent: 88, y_percent: 85) }

  it "keeps people who haven't joined out of a campaign" do
    sign_in(erin)
    visit campaign_path(campaign)
    expect(page).to have_text("You're not authorized for that.")

    visit scene_path(scene)
    expect(page).to have_text("You're not authorized for that.")
  end

  it "doesn't let a player do the Keeper's job, even with a forged request" do
    sign_in(bob)
    visit edit_campaign_path(campaign)
    expect(page).to have_text("You're not authorized for that.")

    page.driver.submit :patch, reveal_clue_path(clue), { mode: "all" }
    expect(clue.clue_reveals.count).to eq(0)

    page.driver.submit :delete, scene_path(scene), {}
    expect(Scene.exists?(scene.id)).to be(true)

    page.driver.submit :patch, make_current_scene_path(scene), {}
    expect(campaign.reload.current_scene).to be_nil
  end

  it "doesn't let a player edit someone else's character" do
    rose = campaign.members.create!(user: create_user("Carol"), character_name: "Rose Delacroix")

    sign_in(bob)
    page.driver.submit :patch, member_path(rose), { member: { san: 0 } }
    expect(rose.reload.san).to be_nil
  end

  it "has no pages for records nobody should list" do
    %w[ /members /clues /clue_reveals /messages /dice_rolls /tokens /scenes ].each do |path|
      expect(Rails.application.routes.recognize_path(path)).not_to include(action: "index")
    rescue ActionController::RoutingError
      next
    end
  end
end
