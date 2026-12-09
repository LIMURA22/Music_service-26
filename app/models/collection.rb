class Collection < ApplicationRecord
  belongs_to :user
  has_many :bookmarks, dependent: :destroy
  has_many :posts, through: :bookmarks

  validates :name, presence: true, length: { maximum: 100 }
end
