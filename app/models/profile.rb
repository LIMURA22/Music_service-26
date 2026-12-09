class Profile < ApplicationRecord
  EXPERIENCE_LEVELS = %w[beginner intermediate advanced pro].freeze

  belongs_to :user

  validates :experience_level, inclusion: { in: EXPERIENCE_LEVELS }, allow_blank: true
  validates :bio, length: { maximum: 160 }
  validates :description, length: { maximum: 3000 }

  def role_tag_list
    role_tags.to_s.split(",").map(&:strip).reject(&:empty?)
  end

  def link_list
    links.to_s.lines.map(&:strip).reject(&:empty?)
  end
end
