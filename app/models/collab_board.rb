class CollabBoard < ApplicationRecord
  STATUSES = %w[open closed].freeze

  belongs_to :user

  validates :title, presence: true, length: { maximum: 200 }
  validates :looking_for, presence: true, length: { maximum: 100 }
  validates :status, inclusion: { in: STATUSES }

  scope :opened, -> { where(status: "open") }
  scope :in_city, ->(city) { city.present? ? where_equals_ci("collab_boards.city", city) : all }
  scope :filter_by_search, lambda { |query|
    query.present? ? where_contains(query, "collab_boards.title", "collab_boards.description") : all
  }
end
