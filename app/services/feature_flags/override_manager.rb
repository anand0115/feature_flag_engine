module FeatureFlags
  class OverrideManager
    def self.upsert(feature:, level:, level_id:, enabled:)
      override = feature.feature_overrides.find_or_initialize_by(
        level: level,
        level_id: level_id
      )

      override.enabled = enabled
      override.save!
      override
    end

    def self.remove(feature:, level:, level_id:)
      override = feature.feature_overrides.find_by(
        level: level,
        level_id: level_id
      )

      raise ActiveRecord::RecordNotFound, "Override not found" unless override

      override.destroy!
    end
  end
end
