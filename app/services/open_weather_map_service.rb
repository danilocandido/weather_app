require "net/http"
require "json"

class OpenWeatherMapService
  API_KEY = ENV.fetch("API_KEY", "YOUR_API_KEY").freeze
  BASE_URI = "https://api.openweathermap.org/data/2.5/weather".freeze
  GEO_URI = "https://api.openweathermap.org/geo/1.0/zip".freeze

  attr_reader :zip_code

  def initialize(zip_code)
    @zip_code = zip_code
  end

  def call
    return Rails.cache.read(cache_key) if Rails.cache.exist?(cache_key)
    return { "error" => "Invalid zip code" } if geo_data.blank? || geo_data["cod"] == "404"

    weather_data.tap do |data|
      data["expires_at"] = 30.minutes.from_now
      Rails.cache.write(cache_key, weather_data, expires_in: 30.minutes)
    end
  rescue JSON::ParserError
    { "error" => "Could not parse API response" }
  end

  private

  def cache_key
    "weather:zip:#{zip_code}"
  end

  def geo_data
    geo_uri = URI("#{GEO_URI}?zip=#{zip_code},us&appid=#{API_KEY}")
    @geo_data ||= http_request(geo_uri)
  end

  def weather_data
    weather_uri = URI("#{BASE_URI}?lat=#{geo_data["lat"]}&lon=#{geo_data["lon"]}&appid=#{API_KEY}&units=imperial")
    @weather_data ||= http_request(weather_uri)
  end

  def http_request(uri)
    response = Net::HTTP.get(uri)
    JSON.parse(response)
  end
end
