require 'rails_helper'

RSpec.describe FeatureFlag, type: :model do
  it "is valid with valid attributes" do
    feature = FeatureFlag.new(name: "new_ui", global_enabled: true)
    expect(feature).to be_valid
  end

  it "is invalid without a name" do
    feature = FeatureFlag.new(global_enabled: true)
    expect(feature).not_to be_valid
  end

  it "does not allow duplicate names" do
    FeatureFlag.create!(name: "test", global_enabled: false)
    duplicate = FeatureFlag.new(name: "test", global_enabled: true)
    expect(duplicate).not_to be_valid
  end
end
