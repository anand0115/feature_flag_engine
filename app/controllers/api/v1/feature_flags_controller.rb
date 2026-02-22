module Api
  module V1
    class FeatureFlagsController < ApplicationController
      before_action :set_feature, only: [:show, :update, :evaluate, :override, :remove_override]

      def index
        render json: FeatureFlag.all
      end

      def show
        render json: @feature
      end

      def create
        feature = FeatureFlag.new(feature_params)

        if feature.save
          render json: feature, status: :created
        else
          render json: { errors: feature.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        if @feature.update(feature_params)
          render json: @feature
        else
          render json: { errors: @feature.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def evaluate
				result = FeatureFlags::Evaluator.enabled?(
					feature_name: @feature.name,
					user_id: params[:user_id],
					group_id: params[:group_id],
					region: params[:region]
				)

				render json: { enabled: result }
			end

			def override
				override = FeatureFlags::OverrideManager.upsert(
					feature: @feature,
					level: params[:level],
					level_id: params[:level_id],
					enabled: params[:enabled]
				)

				render json: override
			rescue ActiveRecord::RecordInvalid => e
				render json: { errors: e.record.errors.full_messages }, status: :unprocessable_entity
			end

      def remove_override
        override = @feature.feature_overrides.find_by(
          level: params[:level],
          level_id: params[:level_id]
        )

        return render json: { error: "Override not found" }, status: :not_found unless override

        override.destroy
        render json: { message: "Override removed" }
      end

      private

      def set_feature
        @feature = FeatureFlag.find_by!(name: params[:name])
      end

      def feature_params
        params.require(:feature_flag).permit(:name, :global_enabled, :description)
      end
    end
  end
end