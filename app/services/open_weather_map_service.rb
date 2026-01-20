require "net/http"
require "json"

class OpenWeatherMapService
  API_KEY = ENV.fetch("API_KEY", "7b26c92417fd3678d52eac12dc870222").freeze
  WEATHER_URI = "https://api.openweathermap.org/data/2.5/weather".freeze
  GEO_URI = "https://api.openweathermap.org/geo/1.0/zip".freeze
  EXPIRES_AT = 30.minutes

  attr_reader :zip_code

  def initialize(zip_code)
    @zip_code = zip_code
  end

  def call
    return Rails.cache.read(cache_key) if Rails.cache.exist?(cache_key)
    return { "error" => "Invalid zip code" } if geo_data.blank? || geo_data["cod"] != "200"

    weather_data.tap do |data|
      data["expires_at"] = EXPIRES_AT.from_now
      Rails.cache.write(cache_key, data, expires_in: EXPIRES_AT)
    end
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
    weather_uri = URI("#{WEATHER_URI}?lat=#{geo_data["lat"]}&lon=#{geo_data["lon"]}&appid=#{API_KEY}&units=imperial")
    @weather_data ||= http_request(weather_uri)
  end

  def http_request(uri)
    response = Net::HTTP.get(uri)
    JSON.parse(response)
    
  rescue JSON::ParserError
    { "cod" => 404, "message" => "Json parse error" }
  rescue Timeout::Error => e
    { "cod" => 504, "message" => "Network error: Request timed out" }
  rescue => e
    { "cod" => 500, "message" => "An unexpected error occurred: #{e.message}" }
  end
end
