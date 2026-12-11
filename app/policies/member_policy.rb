class MemberPolicy < ApplicationPolicy
  # A player edits their own character; the Keeper can edit any investigator (to lower HP or SAN in play)
  def update?
    record.user_id == user.id || (record.investigator? && keeper_of?(record.campaign))
  end

  def edit?
    update?
  end

  # A player can leave, and the Keeper can remove a player. The Keeper's own seat stays.
  def destroy?
    record.investigator? && (record.user_id == user.id || keeper_of?(record.campaign))
  end
end
