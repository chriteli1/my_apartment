class CreateApartments < ActiveRecord::Migration[8.1]
  def change
    create_table :apartments do |t|
      t.references :building, null: false, foreign_key: true
      t.references :resident, null: false, foreign_key: { to_table: :users }
      t.string :unit_number, null: false
      t.integer :floor
      t.text :description

      t.timestamps
    end

    add_index :apartments, [ :building_id, :unit_number ], unique: true
  end
end
