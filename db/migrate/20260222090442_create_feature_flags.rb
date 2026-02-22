class CreateFeatureFlags < ActiveRecord::Migration[8.1]
  def change
    create_table :feature_flags do |t|
      t.string :name
      t.boolean :global_enabled
      t.text :description

      t.timestamps
    end
  end
end
