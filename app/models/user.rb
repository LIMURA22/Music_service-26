class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_one :profile, dependent: :destroy
  accepts_nested_attributes_for :profile, update_only: true
  has_many :posts, dependent: :nullify
  has_many :comments, dependent: :nullify
  has_many :likes, dependent: :destroy
  has_many :collab_boards, dependent: :destroy

  has_many :collections, dependent: :destroy
  has_many :bookmarks, dependent: :destroy
  has_many :bookmarked_posts, through: :bookmarks, source: :post

  has_many :owned_communities, class_name: "Community", foreign_key: :owner_id,
                               dependent: :destroy, inverse_of: :owner
  has_many :community_memberships, dependent: :destroy
  has_many :communities, through: :community_memberships

  has_many :active_subscriptions, class_name: "Subscription", foreign_key: :follower_id,
                                  dependent: :destroy, inverse_of: :follower
  has_many :passive_subscriptions, class_name: "Subscription", foreign_key: :following_id,
                                   dependent: :destroy, inverse_of: :following
  has_many :followings, through: :active_subscriptions, source: :following
  has_many :followers, through: :passive_subscriptions, source: :follower

  mount_uploader :avatar, AvatarUploader
  scope :searchable, -> { where(is_searchable: true) }

  after_create :create_profile!

  def display_name
    candidate = name.presence || email.to_s
    candidate.include?("@") ? candidate.split("@").first : candidate
  end
end
