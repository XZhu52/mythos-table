# == Schema Information
#
# Table name: campaigns
#
#  id               :bigint           not null, primary key
#  description      :text
#  invite_code      :string           not null
#  status           :string           default("planning"), not null
#  title            :string           not null
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  current_scene_id :bigint
#  keeper_id        :bigint           not null
#
# Indexes
#
#  index_campaigns_on_current_scene_id  (current_scene_id)
#  index_campaigns_on_invite_code       (invite_code) UNIQUE
#  index_campaigns_on_keeper_id         (keeper_id)
#
# Foreign Keys
#
#  fk_rails_...  (current_scene_id => scenes.id) ON DELETE => nullify
#  fk_rails_...  (keeper_id => users.id)
#
class Campaign < ApplicationRecord
  # Six letters/digits, skipping look-alikes (0/O, 1/I/L)
  INVITE_ALPHABET = "ABCDEFGHJKMNPQRSTUVWXYZ23456789".chars

  enum :status, { planning: "planning", in_play: "in_play", finished: "finished" }

  belongs_to :keeper, class_name: "User"
  belongs_to :current_scene, class_name: "Scene", optional: true

  has_many :members, dependent: :destroy
  has_many :scenes, dependent: :destroy
  has_many :messages, dependent: :destroy

  has_many :players, through: :members, source: :user
  has_many :clues, through: :scenes

  # Every open page of this campaign re-renders itself (with morphing) when the campaign
  # or anything at its table changes, so each person still sees only what they may see.
  broadcasts_refreshes

  validates :title, presence: true, length: { maximum: 80 }
  validates :invite_code, presence: true, uniqueness: { case_sensitive: false }
  validate :current_scene_belongs_to_this_campaign
  validate :keeper_cannot_change, on: :update

  before_validation :set_invite_code, on: :create
  before_validation { self.invite_code = invite_code.to_s.strip.upcase.presence }

  # keeper_id is the one source of truth for who runs the campaign;
  # their Keeper seat is created automatically.
  after_create :create_keeper_seat

  def self.generate_invite_code
    loop do
      code = Array.new(6) { INVITE_ALPHABET.sample }.join
      return code unless exists?(invite_code: code)
    end
  end

  def keeper_seat
    members.keeper.first
  end

  def investigators
    members.investigator
  end

  def seat_for(user)
    members.find_by(user: user)
  end

  private

  def set_invite_code
    self.invite_code = Campaign.generate_invite_code if invite_code.blank?
  end

  def current_scene_belongs_to_this_campaign
    if current_scene.present? && current_scene.campaign_id != id
      errors.add(:current_scene, "must be a scene in this campaign")
    end
  end

  def keeper_cannot_change
    errors.add(:keeper, "can't be changed after the campaign is created") if keeper_id_changed?
  end

  def create_keeper_seat
    members.create!(user: keeper, role: :keeper, character_name: keeper.display_name)
  end
end
