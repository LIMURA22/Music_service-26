class Tag < ApplicationRecord
  has_many :post_tags, dependent: :destroy
  has_many :posts, through: :post_tags

  validates :name, presence: true, uniqueness: { case_sensitive: false }, length: { maximum: 50 }

  scope :ordered, -> { order(:name) }
end
