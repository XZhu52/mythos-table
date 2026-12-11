class CampaignPolicy < ApplicationPolicy
  # Anyone with a seat at the table: the Keeper or an investigator
  def show?
    seated_at?(record)
  end

  # The clue log, chat, and everything else players do at the table
  def clues?
    show?
  end

  # Only the Keeper runs the campaign: edits it, adds scenes, deletes it
  def update?
    keeper_of?(record)
  end

  def edit?
    update?
  end

  def destroy?
    update?
  end
end
