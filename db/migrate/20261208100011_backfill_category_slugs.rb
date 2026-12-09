class BackfillCategorySlugs < ActiveRecord::Migration[8.1]
  class MigrationCategory < ActiveRecord::Base
    self.table_name = "categories"
  end

  def up
    taken = []
    MigrationCategory.where(slug: nil).find_each do |category|
      base = category.name.to_s.parameterize(locale: :ru).presence || "category"
      slug = base
      slug = "#{base}-#{category.id}" if taken.include?(slug) || MigrationCategory.exists?(slug: slug)
      category.update_columns(slug: slug)
      taken << slug
    end
  end

  def down
  end
end
