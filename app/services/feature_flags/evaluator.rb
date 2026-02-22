module FeatureFlags
  class Evaluator
    CACHE_EXPIRY = 5.minutes
    LEVEL_PRECEDENCE = %w[user group region].freeze

    def self.enabled?(feature_name:, user_id: nil, group_id: nil, region: nil)
      feature = fetch_feature(feature_name)
      resolve(feature, user_id:, group_id:, region:)
    end

    private

    def self.fetch_feature(feature_name)
      Rails.cache.fetch(cache_key(feature_name), expires_in: CACHE_EXPIRY) do
        FeatureFlag
          .includes(:feature_overrides)
          .find_by!(name: feature_name)
      end
    end

    def self.resolve(feature, user_id:, group_id:, region:)
      overrides = feature.feature_overrides

      context = {
        "user"   => user_id,
        "group"  => group_id,
        "region" => region
      }

      LEVEL_PRECEDENCE.each do |level|
        value = context[level]
        next unless value

        result = find_override(overrides, level, value)
        return result unless result.nil?
      end

      feature.global_enabled
    end

    def self.find_override(overrides, level, level_id)
      override = overrides.find do |o|
        o.level == level && o.level_id.to_s == level_id.to_s
      end

      override&.enabled
    end

    def self.cache_key(feature_name)
      "feature_flag:#{feature_name}"
    end
  end
end
