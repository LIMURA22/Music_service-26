class Community < ApplicationRecord
  belongs_to :owner, class_name: "User"
  has_many :memberships, class_name: "CommunityMembership", dependent: :destroy
  has_many :members, through: :memberships, source: :user
  has_many :posts, dependent: :nullify

  validates :name, presence: true, length: { maximum: 100 }
  validates :description, length: { maximum: 2000 }
  validate :name_is_unique_ignoring_case

  scope :search, ->(query) { where_contains(query, "communities.name", "communities.description") }

  after_create :add_owner_as_member

  scope :popular, -> { order(members_count: :desc, created_at: :desc) }

  private

  def name_is_unique_ignoring_case
    return if name.blank?

    duplicates = Community.where_equals_ci("communities.name", name).where.not(id: id)
    errors.add(:name, "уже занято") if duplicates.exists?
  end

  def add_owner_as_member
    memberships.create!(user: owner, role: "owner")
  end
end
