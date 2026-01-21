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

  describe "#call" do
    context "with a valid ZIP code", :vcr do
      subject { described_class.new("90210").call }

      let(:expected_weather_keys) do
        {
          "main" => hash_including("temp"),
          "weather" => an_instance_of(Array),
          "wind" => an_instance_of(Hash)
        }
      end

      it { is_expected.to include(expected_weather_keys) }
    end

    context "with an invalid ZIP code" do
      subject { described_class.new("00000").call }

      it { is_expected.to be_a(Hash) }
      it { expect(subject["error"]).to match("An unexpected error occurred") }
    end

    describe 'when the server responds with an invalid response' do
      subject { described_class.new("90210").call }

      context "when a network error occurs" do
        before do
          allow(Net::HTTP).to receive(:get).and_raise(Net::ReadTimeout)
        end

        it { is_expected.to eq({ "error" => "Network error: Request timed out" }) }
      end

      context "when JSON parsing fails" do
        before do
          allow(Net::HTTP).to receive(:get).and_return("invalid json")
        end

        it { is_expected.to eq({ "error" => "Json parse error" }) }
      end
    end
  end
end
