class TokenPolicy < ApplicationPolicy
  # Players move their own token; the Keeper moves anyone's
  def create?
    record.member.user_id == user.id || keeper_of?(record.scene.campaign)
  end

  def destroy?
    create?
  end
end
