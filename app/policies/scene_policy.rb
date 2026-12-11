class ScenePolicy < ApplicationPolicy
  def show?
    seated_at?(record.campaign)
  end

  # Only the Keeper edits a scene, places clues on it, draws its map, or moves the table to it
  def update?
    keeper_of?(record.campaign)
  end

  def edit?
    update?
  end

  def destroy?
    update?
  end

  def make_current?
    update?
  end

  def map_editor?
    update?
  end

  def map_drawing?
    update?
  end
end
