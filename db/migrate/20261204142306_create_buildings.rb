class CreateBuildings < ActiveRecord::Migration[8.1]
  def change
    create_table :buildings do |t|
      t.references :office, null: false, foreign_key: true
      t.string :name, null: false
      t.string :address
      t.string :postal_code
      t.string :city

      t.timestamps
    end
  end
end
