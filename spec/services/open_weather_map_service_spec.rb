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

    context 'with caching', :vcr do
      let(:memory_store) { ActiveSupport::Cache.lookup_store(:memory_store) }
      let(:zip_code) { '90210' }
      let(:cache_key) { "weather:zip:#{zip_code}" }

      before do
        allow(Rails).to receive(:cache).and_return(memory_store)
        Rails.cache.clear
      end

      it 'populates the cache after a successful API call' do
        expect {
          described_class.new(zip_code).call
        }.to change { Rails.cache.exist?(cache_key) }.from(false).to(true)
      end
    end
  end
end
