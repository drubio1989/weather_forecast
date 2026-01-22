require "net/http"
require "json"

class WeatherService
  OPENWEATHER_ONE_CALL_URL = "https://api.openweathermap.org/data/3.0/onecall".freeze

  def initialize(location)
    @lat = location.fetch(:lat, nil)
    @lon = location.fetch(:lon, nil)
    @zip_code = location.fetch(:zip_code, nil)
  end
  
  def self.call(location)
    new(location).call
  end
  
  def call
    return fetch_weather.merge(cached: false) if @zip_code.blank?

    cache_key = "forecast:#{@zip_code}"
    cached_data = Rails.cache.read(cache_key)
    return cached_data.merge(cached: true) if cached_data.present?

    weather = Rails.cache.fetch(cache_key, expires_in: 30.minutes) do
      fetch_weather
    end

    weather.merge(cached: false)
  end
  
  private
  
  def fetch_weather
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
    
    return nil unless response.is_a?(Net::HTTPSuccess)
    
    results = JSON.parse(response.body) 
    daily = results["daily"]&.first || {}

    {
      temperature: results.dig("current", "temp"),
      high: daily.dig("temp", "max"),
      low: daily.dig("temp", "min")
    }

  end
end