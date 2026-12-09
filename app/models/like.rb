class Like < ApplicationRecord
  LIKEABLE_TYPES = %w[Post Comment].freeze

  belongs_to :user
  belongs_to :likeable, polymorphic: true, counter_cache: true

  validates :likeable_type, inclusion: { in: LIKEABLE_TYPES }
  validates :user_id, uniqueness: { scope: [ :likeable_type, :likeable_id ], message: "уже поставил лайк" }
end
