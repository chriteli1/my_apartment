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

ActiveRecord::Schema[8.1].define(version: 2026_12_08_110202) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "apartments", force: :cascade do |t|
    t.bigint "building_id", null: false
    t.bigint "resident_id", null: false
    t.string "unit_number", null: false
    t.integer "floor"
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["building_id", "unit_number"], name: "index_apartments_on_building_id_and_unit_number", unique: true
    t.index ["building_id"], name: "index_apartments_on_building_id"
    t.index ["resident_id"], name: "index_apartments_on_resident_id"
  end

  create_table "buildings", force: :cascade do |t|
    t.bigint "office_id", null: false
    t.string "name", null: false
    t.string "address"
    t.string "postal_code"
    t.string "city"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["office_id"], name: "index_buildings_on_office_id"
  end

  create_table "office_memberships", force: :cascade do |t|
    t.bigint "office_id", null: false
    t.bigint "user_id", null: false
    t.string "role", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["office_id", "user_id"], name: "index_office_memberships_on_office_id_and_user_id", unique: true
    t.index ["office_id"], name: "index_office_memberships_on_office_id"
    t.index ["user_id"], name: "index_office_memberships_on_user_id"
    t.check_constraint "role::text = ANY (ARRAY['office_admin'::character varying, 'manager'::character varying, 'accountant'::character varying]::text[])", name: "office_memberships_role_check"
  end

  create_table "offices", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "users", force: :cascade do |t|
    t.string "username"
    t.string "email", null: false
    t.string "password_digest"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index "lower((email)::text)", name: "index_users_on_lower_email", unique: true
  end

  add_foreign_key "apartments", "buildings"
  add_foreign_key "apartments", "users", column: "resident_id"
  add_foreign_key "buildings", "offices"
  add_foreign_key "office_memberships", "offices"
  add_foreign_key "office_memberships", "users"
end
