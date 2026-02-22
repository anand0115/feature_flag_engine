require "rails_helper"

RSpec.describe "Api::V1::FeatureFlags", type: :request do
  let(:base_url) { "/api/v1/feature_flags" }

  describe "POST /feature_flags" do
    it "creates a feature flag" do
      post base_url, params: {
        feature_flag: {
          name: "can_view_page",
          global_enabled: false
        }
      }

      expect(response).to have_http_status(:created)
      json = JSON.parse(response.body)
      expect(json["name"]).to eq("can_view_page")
    end

    it "does not allow duplicate feature names" do
      FeatureFlag.create!(name: "duplicate_feature", global_enabled: true)

      post base_url, params: {
        feature_flag: {
          name: "duplicate_feature",
          global_enabled: false
        }
      }

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "GET /feature_flags" do
    it "returns all feature flags" do
      FeatureFlag.create!(name: "f1", global_enabled: true)
      FeatureFlag.create!(name: "f2", global_enabled: false)

      get base_url

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json.size).to eq(2)
    end
  end

  describe "GET /feature_flags/:name" do
    it "returns a specific feature" do
      feature = FeatureFlag.create!(name: "show_feature", global_enabled: true)

      get "#{base_url}/#{feature.name}"

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["name"]).to eq("show_feature")
    end

    it "returns 404 for missing feature" do
      get "#{base_url}/unknown_feature"

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "PATCH /feature_flags/:name" do
    it "updates global state" do
      feature = FeatureFlag.create!(name: "update_feature", global_enabled: false)

      patch "#{base_url}/#{feature.name}", params: {
        feature_flag: { global_enabled: true }
      }

      expect(response).to have_http_status(:ok)
      expect(feature.reload.global_enabled).to eq(true)
    end
  end

  describe "POST /feature_flags/:name/evaluate" do
    let!(:feature) do
      FeatureFlag.create!(name: "can_view_page", global_enabled: false)
    end

    it "returns global default when no overrides exist" do
      post "#{base_url}/can_view_page/evaluate"

      json = JSON.parse(response.body)
      expect(json["enabled"]).to eq(false)
    end

    it "uses group override if present" do
      FeatureOverride.create!(
        feature_flag: feature,
        level: "group",
        level_id: 2,
        enabled: true
      )

      post "#{base_url}/can_view_page/evaluate", params: {
        group_id: 2
      }

      json = JSON.parse(response.body)
      expect(json["enabled"]).to eq(true)
    end

    it "gives user override higher precedence than group" do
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

      post "#{base_url}/can_view_page/evaluate", params: {
        user_id: 7,
        group_id: 2
      }

      json = JSON.parse(response.body)
      expect(json["enabled"]).to eq(false)
    end
  end

  describe "POST /feature_flags/:name/override" do
    let!(:feature) do
      FeatureFlag.create!(name: "override_feature", global_enabled: false)
    end

    it "creates an override" do
      post "#{base_url}/override_feature/override", params: {
        level: "group",
        level_id: 3,
        enabled: true
      }

      expect(response).to have_http_status(:ok)
      expect(feature.feature_overrides.count).to eq(1)
    end

    it "updates existing override" do
      FeatureOverride.create!(
        feature_flag: feature,
        level: "group",
        level_id: 3,
        enabled: false
      )

      post "#{base_url}/override_feature/override", params: {
        level: "group",
        level_id: 3,
        enabled: true
      }

      expect(feature.feature_overrides.first.reload.enabled).to eq(true)
    end
  end

  describe "DELETE /feature_flags/:name/remove_override" do
    let!(:feature) do
      FeatureFlag.create!(name: "remove_feature", global_enabled: false)
    end

    it "removes an override" do
      FeatureOverride.create!(
        feature_flag: feature,
        level: "group",
        level_id: 5,
        enabled: true
      )

      delete "#{base_url}/remove_feature/remove_override", params: {
        level: "group",
        level_id: 5
      }

      expect(response).to have_http_status(:ok)
      expect(feature.feature_overrides.count).to eq(0)
    end

    it "returns 404 when override not found" do
      delete "#{base_url}/remove_feature/remove_override", params: {
        level: "group",
        level_id: 99
      }

      expect(response).to have_http_status(:not_found)
    end

    it "uses region override when no user/group override exists" do
      feature = FeatureFlag.create!(name: "regional_feature", global_enabled: false)

      FeatureOverride.create!(
        feature_flag: feature,
        level: "region",
        level_id: "IN",
        enabled: true
      )

      post "/api/v1/feature_flags/regional_feature/evaluate",
          params: { region: "IN" }

      json = JSON.parse(response.body)
      expect(json["enabled"]).to eq(true)
    end
  end
end
