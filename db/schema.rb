# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_08_100011) do
  create_table "bookmarks", force: :cascade do |t|
    t.integer "collection_id"
    t.datetime "created_at", null: false
    t.integer "post_id", null: false
    t.integer "user_id", null: false
    t.index ["collection_id"], name: "index_bookmarks_on_collection_id"
    t.index ["post_id"], name: "index_bookmarks_on_post_id"
    t.index ["user_id", "post_id", "collection_id"], name: "index_bookmarks_on_user_id_and_post_id_and_collection_id", unique: true
    t.index ["user_id"], name: "index_bookmarks_on_user_id"
  end

  create_table "categories", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name"
    t.integer "parent_id"
    t.integer "position", default: 0, null: false
    t.string "slug"
    t.datetime "updated_at", null: false
    t.index ["parent_id"], name: "index_categories_on_parent_id"
    t.index ["slug"], name: "index_categories_on_slug", unique: true
  end

  create_table "collab_boards", force: :cascade do |t|
    t.string "city"
    t.datetime "created_at", null: false
    t.date "deadline"
    t.text "description"
    t.string "genre"
    t.string "looking_for"
    t.string "status", default: "open", null: false
    t.string "title"
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["status"], name: "index_collab_boards_on_status"
    t.index ["user_id"], name: "index_collab_boards_on_user_id"
  end

  create_table "collections", force: :cascade do |t|
    t.string "cover_image"
    t.datetime "created_at", null: false
    t.text "description"
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["user_id"], name: "index_collections_on_user_id"
  end

  create_table "comments", force: :cascade do |t|
    t.text "body"
    t.datetime "created_at", null: false
    t.datetime "deleted_at"
    t.integer "likes_count", default: 0, null: false
    t.integer "parent_id"
    t.integer "post_id", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id"
    t.index ["parent_id"], name: "index_comments_on_parent_id"
    t.index ["post_id"], name: "index_comments_on_post_id"
    t.index ["user_id"], name: "index_comments_on_user_id"
  end

  create_table "communities", force: :cascade do |t|
    t.string "cover_image"
    t.datetime "created_at", null: false
    t.text "description"
    t.integer "members_count", default: 0, null: false
    t.string "name", null: false
    t.integer "owner_id", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_communities_on_name", unique: true
    t.index ["owner_id"], name: "index_communities_on_owner_id"
  end

  create_table "community_memberships", force: :cascade do |t|
    t.integer "community_id", null: false
    t.datetime "created_at", null: false
    t.string "role", default: "member", null: false
    t.integer "user_id", null: false
    t.index ["community_id"], name: "index_community_memberships_on_community_id"
    t.index ["user_id", "community_id"], name: "index_community_memberships_on_user_id_and_community_id", unique: true
    t.index ["user_id"], name: "index_community_memberships_on_user_id"
  end

  create_table "likes", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "likeable_id", null: false
    t.string "likeable_type", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["likeable_type", "likeable_id"], name: "index_likes_on_likeable"
    t.index ["user_id", "likeable_type", "likeable_id"], name: "index_likes_uniqueness", unique: true
    t.index ["user_id"], name: "index_likes_on_user_id"
  end

  create_table "post_tags", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "post_id", null: false
    t.integer "tag_id", null: false
    t.datetime "updated_at", null: false
    t.index ["post_id"], name: "index_post_tags_on_post_id"
    t.index ["tag_id"], name: "index_post_tags_on_tag_id"
  end

  create_table "posts", force: :cascade do |t|
    t.string "audio_file"
    t.integer "category_id"
    t.integer "comments_count", default: 0, null: false
    t.integer "community_id"
    t.datetime "created_at", null: false
    t.text "description"
    t.integer "likes_count", default: 0, null: false
    t.string "post_image"
    t.string "post_type", default: "article", null: false
    t.string "status", default: "pending"
    t.string "title"
    t.datetime "updated_at", null: false
    t.integer "user_id"
    t.string "video_url"
    t.integer "views_count", default: 0, null: false
    t.index ["category_id"], name: "index_posts_on_category_id"
    t.index ["community_id"], name: "index_posts_on_community_id"
    t.index ["post_type"], name: "index_posts_on_post_type"
    t.index ["status"], name: "index_posts_on_status"
    t.index ["user_id"], name: "index_posts_on_user_id"
  end

  create_table "profiles", force: :cascade do |t|
    t.string "bio"
    t.string "city"
    t.datetime "created_at", null: false
    t.text "description"
    t.string "experience_level"
    t.string "instrument"
    t.text "links"
    t.string "role_tags"
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["user_id"], name: "index_profiles_on_user_id", unique: true
  end

  create_table "subscriptions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "follower_id", null: false
    t.integer "following_id", null: false
    t.index ["follower_id", "following_id"], name: "index_subscriptions_on_follower_id_and_following_id", unique: true
    t.index ["follower_id"], name: "index_subscriptions_on_follower_id"
    t.index ["following_id"], name: "index_subscriptions_on_following_id"
  end

  create_table "tags", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name"
    t.datetime "updated_at", null: false
  end

  create_table "users", force: :cascade do |t|
    t.boolean "admin", default: false
    t.string "avatar"
    t.datetime "created_at", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.boolean "is_searchable", default: true
    t.string "name"
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.string "telegram"
    t.datetime "updated_at", null: false
    t.string "vk"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "bookmarks", "collections"
  add_foreign_key "bookmarks", "posts"
  add_foreign_key "bookmarks", "users"
  add_foreign_key "categories", "categories", column: "parent_id"
  add_foreign_key "collab_boards", "users"
  add_foreign_key "collections", "users"
  add_foreign_key "comments", "comments", column: "parent_id"
  add_foreign_key "comments", "posts"
  add_foreign_key "comments", "users"
  add_foreign_key "communities", "users", column: "owner_id"
  add_foreign_key "community_memberships", "communities"
  add_foreign_key "community_memberships", "users"
  add_foreign_key "likes", "users"
  add_foreign_key "post_tags", "posts"
  add_foreign_key "post_tags", "tags"
  add_foreign_key "posts", "categories"
  add_foreign_key "posts", "communities"
  add_foreign_key "posts", "users"
  add_foreign_key "profiles", "users"
  add_foreign_key "subscriptions", "users", column: "follower_id"
  add_foreign_key "subscriptions", "users", column: "following_id"
end
