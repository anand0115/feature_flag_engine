class FeatureFlag < ApplicationRecord
  has_many :feature_overrides, dependent: :destroy

	after_commit :clear_cache
	
  validates :name, presence: true,
                   uniqueness: { case_sensitive: false }
  validates :global_enabled, inclusion: { in: [true, false] }

	private

	def clear_cache
		Rails.cache.delete(cache_key)
	end

	def cache_key
		"feature_flag:#{name}"
	end
end
