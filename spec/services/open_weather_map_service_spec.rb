require "rails_helper"

RSpec.describe OpenWeatherMapService do
  API_KEY = "aabbccdd"

  around do |example|
    original = ENV["API_KEY"]
    ENV["API_KEY"] = API_KEY
    example.run
    ENV["API_KEY"] = original
  end

  before(:each) do
    stub_const("OpenWeatherMapService::API_KEY", API_KEY)
  end

  describe "call" do
    context "with a valid ZIP code" do
      it "returns weather data", :vcr do
        result = described_class.new("90210").call

        expect(result).to be_a(Hash)
        expect(result).not_to have_key("error")
        expect(result).to have_key("main")
        expect(result["main"]).to have_key("temp")
      end
    end

    context "with an invalid ZIP code" do
      it "returns an error hash", :vcr do
        result = described_class.new("00000").call

        expect(result).to be_a(Hash)
        expect(result["error"]).to match("An unexpected error occurred")
      end
    end
  end
end
