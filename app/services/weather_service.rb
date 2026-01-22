require "net/http"
require "json"

class WeatherService
  OPENWEATHER_ONE_CALL_URL = "https://api.openweathermap.org/data/3.0/onecall".freeze

  def initialize(location)
    @lat = location.fetch(:lat,nil)
    @lon = location.fetch(:lon, nil)
    @zip_code = location.fetch(:location, nil)
  end
  
  def self.call(location)
    new(location).call
  end
  
  def call
    cache_key = "forecast:#{@zip_code}"
    
    cached_data = Rails.cache.read(cache_key)
    return cached_data.merge(cached: true) if cached_data.present?
    
    if cached_data.present?
  Rails.logger.info("WEATHER CACHE HIT for zip #{@zip_code}")
  return cached_data.merge(cached: true)
end

Rails.logger.info("WEATHER CACHE MISS for zip #{@zip_code}")
    
    Rails.cache.fetch("#{cache_key}", expires_in: 30.minutes) do
      uri = URI(OPENWEATHER_ONE_CALL_URL)
      uri.query = URI.encode_www_form(
        lat: @lat,
        lon: @lon,
        units: "imperial", 
        exclude: "minutely,hourly,alerts", 
        appid: Rails.application.credentials.dig(:openweather, :api_key)
      )
      
      request = Net::HTTP::Get.new(uri)

      response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) do |http|
        http.request(request)
      end
      
      results = JSON.parse(response.body) if response.is_a?(Net::HTTPSuccess)
      
      {
        temperature: results.dig("current", "temp"),
        high: results.dig("daily", 0, "temp", "max"),
        low: results.dig("daily", 0, "temp", "min")
      }
    end.merge(cached: false)
  end
end