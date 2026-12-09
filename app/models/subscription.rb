class Subscription < ApplicationRecord
  belongs_to :follower, class_name: "User"
  belongs_to :following, class_name: "User"

  validates :following_id, uniqueness: { scope: :follower_id, message: "подписка уже есть" }
  validate :cannot_follow_self

  private

  def cannot_follow_self
    errors.add(:following, "нельзя подписаться на себя") if follower_id.present? && follower_id == following_id
  end
end
