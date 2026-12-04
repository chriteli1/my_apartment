class CreateOfficeMemberships < ActiveRecord::Migration[8.1]
  def change
    create_table :office_memberships do |t|
      t.references :office, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :role, null: false

      t.timestamps
    end

    add_index :office_memberships, [ :office_id, :user_id ], unique: true
    add_check_constraint :office_memberships,
      "role IN ('office_admin', 'manager', 'accountant')",
      name: "office_memberships_role_check"
  end
end
