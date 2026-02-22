class CreateFeatureOverrides < ActiveRecord::Migration[8.1]
  def change
    create_table :feature_overrides do |t|
      t.references :feature_flag, null: false, foreign_key: true
      t.string :level
      t.integer :level_id
      t.boolean :enabled

      t.timestamps
    end
  end
end
