class ChangeFeatureOverrideLevelIdToString < ActiveRecord::Migration[8.1]
  def change
    change_column :feature_overrides, :level_id, :string
  end
end
