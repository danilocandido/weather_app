require "rails_helper"
require "timecop"

RSpec.describe "GET /weather", type: :request do
  API_KEY = "aabbccdd"

  before(:each) do
    stub_const("OpenWeatherMapService::API_KEY", API_KEY)
  end

  let(:zip) { "90210" }

  describe "when requesting weather by ZIP" do
    context "with a valid zip code" do
      let(:weather_hash) do
        {
          "main" => { "temp" => 70, "temp_max" => 75, "temp_min" => 65 },
          "weather" => [{ "description" => "sunny" }],
          "name" => "Beverly Hills",
          "expires_at" => Time.current
        }
      end

      before do
        allow(OpenWeatherMapService).to receive(:new).with(zip).and_return(double(call: weather_hash))
      end

      it "returns 200 OK and renders the forecast" do
        get "/weather", params: { zip_code: zip }

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Current temperature")
        expect(response.body).to include("Beverly Hills")
      end

      it "returns 304 Not Modified when client revalidates with Last-Modified" do
        Timecop.freeze do
          get "/weather", params: { zip_code: zip }
          last_modified = response.headers["Last-Modified"]

          get "/weather", params: { zip_code: zip }, headers: { "If-Modified-Since" => last_modified }
          expect(response).to have_http_status(:not_modified)
        end
      end
    end

    context "when cache expires after 30 minutes" do
      it "returns fresh data when cache expires after 30 minutes", vcr: { allow_playback_repeats: true } do
        Timecop.freeze(Time.current) do
          get "/weather", params: { zip_code: zip }

          expect(response).to have_http_status(:ok)
        end

        Timecop.freeze(31.minutes.from_now) do
          get "/weather", params: { zip_code: zip }

          expect(response).to have_http_status(:ok)
        end
      end
    end

    context "with an invalid zip code parameter" do
      let(:zip) { "invalid-zip" }

      before do
        allow(OpenWeatherMapService).to receive(:new).with(zip).and_return(double(call: { "error" => "Invalid zip code" }))
      end

      it "returns 200 OK and shows an error message for invalid parameter" do
        get "/weather", params: { zip_code: zip }

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Invalid zip code")
      end
    end

    context "when the external service raises an exception" do
      let(:zip) { "99999" }

      before do
        allow(OpenWeatherMapService).to receive(:new).with(zip).and_raise(StandardError.new())
      end

      it "propagates the error as 500 Internal Server Error" do
        expect {
          get "/weather", params: { zip_code: zip }
        }.to raise_error(StandardError)
      end
    end
  end
end
