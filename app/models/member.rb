# == Schema Information
#
# Table name: members
#
#  id             :bigint           not null, primary key
#  age            :integer
#  app            :integer
#  bio            :text
#  character_name :string           not null
#  con            :integer
#  dex            :integer
#  edu            :integer
#  hp             :integer
#  hp_max         :integer
#  int            :integer
#  luck           :integer
#  mp             :integer
#  occupation     :string
#  pow            :integer
#  role           :string           default("investigator"), not null
#  san            :integer
#  siz            :integer
#  str            :integer
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#  campaign_id    :bigint           not null
#  user_id        :bigint           not null
#
# Indexes
#
#  index_members_on_campaign_id              (campaign_id)
#  index_members_on_campaign_id_and_user_id  (campaign_id,user_id) UNIQUE
#  index_members_on_user_id                  (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (campaign_id => campaigns.id)
#  fk_rails_...  (user_id => users.id)
#
class Member < ApplicationRecord
  include ImageUpload

  CHARACTERISTICS = { "str" => "STR", "con" => "CON", "siz" => "SIZ", "dex" => "DEX", "app" => "APP", "int" => "INT", "pow" => "POW", "edu" => "EDU" }
  SHEET_FIELDS = %i[ occupation age bio san hp hp_max mp luck ] + CHARACTERISTICS.keys.map(&:to_sym)

  enum :role, { keeper: "keeper", investigator: "investigator" }

  belongs_to :campaign
  belongs_to :user

  has_image_upload :avatar

  has_many :clue_reveals, dependent: :destroy
  has_many :revealed_clues, through: :clue_reveals, source: :clue
  has_many :messages, dependent: :nullify
  has_many :tokens, dependent: :destroy

  broadcasts_refreshes_to :campaign

  validates :character_name, presence: true, length: { maximum: 60 }
  validates :user_id, uniqueness: { scope: :campaign_id, message: "already has a seat in this campaign" }
  validate :keeper_role_matches_campaign_keeper

  # Character sheet (Call of Cthulhu 7th edition)
  CHARACTERISTICS.each_key do |stat|
    validates stat, numericality: { only_integer: true, in: 1..200 }, allow_nil: true
  end
  validates :san, :luck, :mp, :hp, numericality: { only_integer: true, in: 0..99 }, allow_nil: true
  validates :hp_max, numericality: { only_integer: true, in: 1..99 }, allow_nil: true
  validates :age, numericality: { only_integer: true, in: 1..150 }, allow_nil: true
  validates :occupation, length: { maximum: 60 }
  validates :bio, length: { maximum: 4000 }
  validate :hp_within_max

  # Fill derived values the way the rules do, when left blank
  before_validation :fill_derived_stats, unless: :keeper?

  scope :seating_order, -> { order(role: :desc, created_at: :asc) }

  # The name shown at the table: the character, or the Keeper's own name
  def display_name
    keeper? ? user.display_name : character_name
  end

  # "SAN62 HP13/13 DEX55", shown next to every chat line
  def status_line
    parts = []
    parts << "SAN#{san}" if san
    parts << (hp_max ? "HP#{hp}/#{hp_max}" : "HP#{hp}") if hp
    parts << "DEX#{dex}" if dex
    parts.join(" ")
  end

  def wounded?
    hp.present? && hp_max.present? && hp <= hp_max / 2
  end

  # Values a dice command can use, keyed by lowercase stat name ("dex", "san", "luck"...)
  def stat_values
    (CHARACTERISTICS.keys + %w[ san luck ]).each_with_object({}) do |stat, values|
      values[stat] = public_send(stat) if public_send(stat)
    end
  end

  # What shows on the map and in the clue panel for this seat
  def visible_clues
    keeper? ? campaign.clues : revealed_clues
  end

  # Every clue this seat can see in the campaign, for the clue panel and clue log.
  # Keeper: every clue (with who has seen it). Investigator: their reveals, newest first.
  def clue_panel
    if keeper?
      campaign.clues.includes(:scene, { clue_reveals: :member }, { image_upload_attachment: :blob }).order(:created_at)
    else
      clue_reveals.includes(clue: [ :scene, { image_upload_attachment: :blob } ]).order(created_at: :desc)
    end
  end

  private

  def fill_derived_stats
    self.hp_max = (con + siz) / 10 if hp_max.nil? && con && siz
    self.hp = hp_max if hp.nil? && hp_max
    self.mp = pow / 5 if mp.nil? && pow
    self.san = [ pow, 99 ].min if san.nil? && pow
  end

  def hp_within_max
    if hp && hp_max && hp > hp_max
      errors.add(:hp, "can't be more than max HP (#{hp_max})")
    end
  end

  # Only the campaign's keeper may hold the Keeper seat, and they may not hold any other seat
  def keeper_role_matches_campaign_keeper
    return if campaign.nil? || user_id.nil?

    is_campaign_keeper = user_id == campaign.keeper_id

    if keeper? && !is_campaign_keeper
      errors.add(:role, "can only be keeper for the campaign's keeper")
    elsif !keeper? && is_campaign_keeper
      errors.add(:role, "must be keeper for the campaign's keeper")
    end
  end
end
