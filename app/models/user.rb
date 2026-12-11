# == Schema Information
#
# Table name: users
#
#  id                     :bigint           not null, primary key
#  display_name           :string           not null
#  email                  :string           default(""), not null
#  encrypted_password     :string           default(""), not null
#  remember_created_at    :datetime
#  reset_password_sent_at :datetime
#  reset_password_token   :string
#  created_at             :datetime         not null
#  updated_at             :datetime         not null
#
# Indexes
#
#  index_users_on_email                 (email) UNIQUE
#  index_users_on_reset_password_token  (reset_password_token) UNIQUE
#
class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  # Campaigns this user runs as Keeper
  has_many :kept_campaigns, class_name: "Campaign", foreign_key: :keeper_id, inverse_of: :keeper, dependent: :destroy

  # One seat per campaign this user plays in (the Keeper has a seat too)
  has_many :members, dependent: :destroy
  has_many :joined_campaigns, through: :members, source: :campaign

  validates :display_name, presence: true, length: { maximum: 40 }
end
