class WeatherController < ApplicationController
  def index
  end

  def show
    # support either ?zip_code=90210 or form scopes like weather[zip_code]
    @zip_code = params[:zip_code] || params.dig(:weather, :zip_code) || params.dig(:weather, "zip_code")

    Rails.logger.debug "WeatherController#show params=#{params.to_unsafe_h.inspect} extracted_zip=#{@zip_code.inspect}"

    @weather_data = @zip_code.present? ? OpenWeatherMapService.weather_by_zip(@zip_code) : nil

    respond_to do |format|
      format.html
      format.turbo_stream
    end
  end
end
