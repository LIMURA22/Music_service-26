class Bookmark < ApplicationRecord
  belongs_to :user
  belongs_to :post
  belongs_to :collection, optional: true

  validates :post_id, uniqueness: { scope: [ :user_id, :collection_id ], message: "уже сохранён" }
  validate :collection_belongs_to_user

  private

  def collection_belongs_to_user
    return if collection.nil? || collection.user_id == user_id

    errors.add(:collection, "принадлежит другому пользователю")
  end
end
