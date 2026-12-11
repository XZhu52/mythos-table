class ApplicationPolicy < ActionPolicy::Base
  private

  # Has this user taken a seat (as Keeper or investigator) at the campaign's table?
  def seated_at?(campaign)
    campaign.members.exists?(user_id: user.id)
  end

  def keeper_of?(campaign)
    campaign.keeper_id == user.id
  end
end
