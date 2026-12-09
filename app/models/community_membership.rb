class CommunityMembership < ApplicationRecord
  ROLES = %w[member moderator owner].freeze

  belongs_to :user
  belongs_to :community, counter_cache: :members_count

  validates :role, inclusion: { in: ROLES }
  validates :user_id, uniqueness: { scope: :community_id, message: "уже состоит в сообществе" }
end
