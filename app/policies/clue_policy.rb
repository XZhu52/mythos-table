class CluePolicy < ApplicationPolicy
  # Only the Keeper changes clues and decides who sees them
  def update?
    keeper_of?(record.campaign)
  end

  def edit?
    update?
  end

  def destroy?
    update?
  end

  def reveal?
    update?
  end
end
