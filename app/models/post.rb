class Post < ApplicationRecord
  STATUSES = %w[pending approved rejected].freeze
  POST_TYPES = %w[article track video collab].freeze
  SORTS = {
    "new" => { created_at: :desc },
    "popular" => { likes_count: :desc, created_at: :desc },
    "discussed" => { comments_count: :desc, created_at: :desc },
    "viewed" => { views_count: :desc, created_at: :desc }
  }.freeze

  belongs_to :user, optional: true
  belongs_to :category, optional: true
  belongs_to :community, optional: true
  has_many :comments, -> { where(deleted_at: nil) }, inverse_of: :post
  has_many :likes, as: :likeable, dependent: :destroy
  has_many :post_tags, dependent: :destroy
  has_many :tags, through: :post_tags
  has_many :bookmarks, dependent: :destroy

  mount_uploader :post_image, PostImageUploader
  mount_uploader :audio_file, AudioFileUploader

  validates :title, presence: true, length: { maximum: 200 }
  validates :status, inclusion: { in: STATUSES }
  validates :post_type, inclusion: { in: POST_TYPES }
  validates :video_url, format: { with: %r{\Ahttps?://\S+\z}, message: "должна начинаться с http:// или https://" },
                        allow_blank: true

  before_destroy :purge_comments

  scope :approved, -> { where(status: "approved") }
  scope :pending, -> { where(status: "pending") }
  scope :rejected, -> { where(status: "rejected") }
  scope :of_type, ->(type) { where(post_type: type) }
  scope :in_category, ->(category) { where(category_id: category.self_and_descendant_ids) }
  scope :tagged_with, ->(tag_name) { joins(:tags).where(tags: { name: tag_name }) }
  scope :search, ->(query) { where_contains(query, "posts.title", "posts.description") }
  scope :sorted_by, ->(sort) { order(SORTS.fetch(sort.to_s, SORTS["new"])) }

  STATUSES.each do |status_name|
    define_method(:"#{status_name}?") { status == status_name }
  end

  def register_view!
    self.class.update_counters(id, views_count: 1)
  end

  private

  def purge_comments
    comment_ids = Comment.where(post_id: id).select(:id)
    Like.where(likeable_type: "Comment", likeable_id: comment_ids).delete_all
    Comment.where(post_id: id).delete_all
  end
end
