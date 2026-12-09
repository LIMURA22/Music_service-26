class CreateCollectionsAndBookmarks < ActiveRecord::Migration[8.1]
  def change
    create_table :collections do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name, null: false
      t.text   :description
      t.string :cover_image

      t.timestamps
    end

    create_table :bookmarks do |t|
      t.references :user, null: false, foreign_key: true
      t.references :post, null: false, foreign_key: true
      t.references :collection, foreign_key: true, null: true

      t.datetime :created_at, null: false
    end

    add_index :bookmarks, [ :user_id, :post_id, :collection_id ], unique: true
  end
end
