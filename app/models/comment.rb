class Comment < ApplicationRecord
  belongs_to :post, counter_cache: true
  belongs_to :user, optional: true
  belongs_to :parent, class_name: "Comment", optional: true
  has_many :replies, -> { where(deleted_at: nil).order(:created_at) },
           class_name: "Comment", foreign_key: :parent_id, dependent: :destroy, inverse_of: :parent
  has_many :likes, as: :likeable, dependent: :destroy

  validates :body, presence: true, length: { maximum: 2000 }
  validate :parent_belongs_to_same_post

  scope :active, -> { where(deleted_at: nil) }
  scope :deleted, -> { where.not(deleted_at: nil) }
  scope :roots, -> { where(parent_id: nil) }

  after_update :sync_post_comments_count, if: :saved_change_to_deleted_at?

  def deleted?
    deleted_at.present?
  end

  private

  def parent_belongs_to_same_post
    return if parent.nil? || parent.post_id == post_id

    errors.add(:parent, "должен относиться к тому же посту")
  end

  def sync_post_comments_count
    delta = deleted? ? -1 : 1
    Post.update_counters(post_id, comments_count: delta)
  end
end
