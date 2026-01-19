class WeatherController < ApplicationController
  def index; end

  def show
    @weather_data = OpenWeatherMapService.new(params[:zip_code]).call

    fresh_when last_modified: @weather_data["expires_at"], public: true

    respond_to do |format|
      format.html
      format.turbo_stream
    end
  end
end
