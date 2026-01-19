require "net/http"
require "json"

class OpenWeatherMapService
  API_KEY = ENV.fetch("API_KEY", "YOUR_API_KEY").freeze
  BASE_URI = "https://api.openweathermap.org/data/2.5/weather".freeze
  GEO_URI = "http://api.openweathermap.org/geo/1.0/zip".freeze

  def self.weather_by_zip(zip_code)
    geo_uri = URI("#{GEO_URI}?zip=#{zip_code},us&appid=#{API_KEY}")
    geo_response = Net::HTTP.get(geo_uri)
    geo_data = JSON.parse(geo_response)
    puts "geo_uri #{geo_uri}"
    puts "geo_response #{geo_response}"
    puts "geo_data #{geo_data}"

    return { error: "Invalid zip code" } if geo_data.empty?

    lat = geo_data["lat"]
    lon = geo_data["lon"]

    weather_uri = URI("#{BASE_URI}?lat=#{lat}&lon=#{lon}&appid=#{API_KEY}&units=imperial")
    weather_response = Net::HTTP.get(weather_uri)
    JSON.parse(weather_response)
  rescue JSON::ParserError
    { error: "Could not parse API response" }
  end
end
