class FeatureOverride < ApplicationRecord
  belongs_to :feature_flag

  enum :level, {
    user: "user",
    group: "group",
    region: "region"
  }, prefix: true

  after_commit :clear_feature_cache
  
  validates :level, presence: true
  validates :level_id, presence: true
  validates :enabled, inclusion: { in: [true, false] }

  validates :level_id,
            uniqueness: {
              scope: [:feature_flag_id, :level],
              message: "override already exists for this feature and level"
            }

  private

  def clear_feature_cache
    Rails.cache.delete("feature_flag:#{feature_flag.name}")
  end
end
