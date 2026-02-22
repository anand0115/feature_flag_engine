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

ActiveRecord::Schema[8.1].define(version: 2026_02_22_092009) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "feature_flags", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.boolean "global_enabled"
    t.string "name"
    t.datetime "updated_at", null: false
  end

  create_table "feature_overrides", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.boolean "enabled"
    t.bigint "feature_flag_id", null: false
    t.string "level"
    t.integer "level_id"
    t.datetime "updated_at", null: false
    t.index ["feature_flag_id"], name: "index_feature_overrides_on_feature_flag_id"
  end

  add_foreign_key "feature_overrides", "feature_flags"
end
