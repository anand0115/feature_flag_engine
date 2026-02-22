require 'rails_helper'

RSpec.describe FeatureFlags::Evaluator do
  let!(:feature) do
    FeatureFlag.create!(
      name: "can_view_page",
      global_enabled: false
    )
  end

  it "returns global default when no overrides exist" do
    result = described_class.enabled?(
      feature_name: "can_view_page"
    )

    expect(result).to eq(false)
  end

	it "uses group override when present" do
		FeatureOverride.create!(
			feature_flag: feature,
			level: "group",
			level_id: 2,
			enabled: true
		)

		result = described_class.enabled?(
			feature_name: "can_view_page",
			group_id: 2
		)

		expect(result).to eq(true)
	end

	it "gives user override precedence over group" do
		FeatureOverride.create!(
			feature_flag: feature,
			level: "group",
			level_id: 2,
			enabled: true
		)

		FeatureOverride.create!(
			feature_flag: feature,
			level: "user",
			level_id: 7,
			enabled: false
		)

		result = described_class.enabled?(
			feature_name: "can_view_page",
			user_id: 7,
			group_id: 2
		)

		expect(result).to eq(false)
	end
end
