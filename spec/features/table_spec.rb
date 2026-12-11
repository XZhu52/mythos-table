require "rails_helper"

describe "The table" do
  it "lets a Keeper set up a scene, a player join, and the player see only revealed clues" do
    alice, bob = create_user("Alice"), create_user("Bob")

    sign_in(alice)
    visit "/"
    fill_in "Title", with: "The Lantern Street Affair"
    click_on "Create campaign"
    expect(page).to have_text("Share the invite code")
    campaign = Campaign.last

    click_on "Add a scene"
    fill_in "Title", with: "Hotel Lobby"
    click_on "Add scene"
    scene = campaign.scenes.last

    sign_in(bob)
    visit "/join"
    fill_in "Invite code", with: campaign.invite_code.downcase
    fill_in "Your investigator's name", with: "Harvey Walters"
    click_on "Take a seat"
    expect(page).to have_text("Welcome to The Lantern Street Affair, Harvey Walters.")

    sign_in(alice)
    visit scene_path(scene)
    fill_in "Title", with: "Guest register"
    fill_in "What the investigators learn", with: "Room 12 is still paid for."
    click_on "Place clue"
    page.driver.submit :post, scene_clues_path(scene), { clue: { title: "Loose floorboard", x_percent: 48, y_percent: 18 } }
    clue = scene.clues.find_by(title: "Guest register")
    page.driver.submit :patch, reveal_clue_path(clue), { mode: "all" }
    expect(page).to have_text("\"Guest register\" is revealed to everyone.")

    sign_in(bob)
    visit scene_path(scene)
    # The clue details are in the page (shown when a pin is clicked); the hidden clue isn't in it at all
    expect(page).to have_text(:all, "Room 12 is still paid for.")
    expect(page).not_to have_text(:all, "Loose floorboard")
  end
end
