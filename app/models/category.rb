class Category < ApplicationRecord
  belongs_to :parent, class_name: "Category", optional: true
  has_many :children, -> { order(:position, :name) },
           class_name: "Category", foreign_key: "parent_id", dependent: :nullify, inverse_of: :parent
  has_many :posts, dependent: :nullify

  validates :name, presence: true, length: { maximum: 100 }
  validates :slug, presence: true, uniqueness: true,
                   format: { with: /\A[a-z0-9-]+\z/, message: "только латиница, цифры и дефис" }
  validate :parent_is_not_self

  before_validation :generate_slug, if: -> { slug.blank? && name.present? }

  scope :roots, -> { where(parent_id: nil) }
  scope :ordered, -> { order(:position, :name) }

  def self.find_by_slug_or_id!(value)
    find_by(slug: value.to_s) || find(value)
  end

  def self_and_descendant_ids
    ids = [ id ]
    frontier = [ id ]
    while frontier.any?
      frontier = Category.where(parent_id: frontier).pluck(:id) - ids
      ids.concat(frontier)
    end
    ids
  end

  private

  def generate_slug
    self.slug = name.parameterize(locale: :ru).presence || "category-#{SecureRandom.hex(3)}"
  end

  def parent_is_not_self
    errors.add(:parent, "не может быть самим разделом") if parent_id.present? && parent_id == id
  end
end
