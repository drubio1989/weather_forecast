require "net/http"
require "json"

class GeocodingService
  NOMINATIM_API_URL = "https://nominatim.openstreetmap.org/search".freeze

  def initialize(address)
    @address = address
  end
  
  def self.call(address)
    new(address).call
  end
  
  def call
    uri = URI(NOMINATIM_API_URL)
    uri.query = URI.encode_www_form(
      q: @address,
      format: "json",
      addressdetails: 1,
      countrycodes: "us",
      limit: 1
    )
    
    request = Net::HTTP::Get.new(uri)
    request["User-Agent"] = "ForecastApp/1.0 (drubio1989@gmail.com)".freeze
    
    response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) do |http|
      http.request(request)
    end
    
    results = JSON.parse(response.body).first if response.is_a?(Net::HTTPSuccess)
   
    zip_code = results.dig("address", "postcode")
    lat = results.dig("lat")
    lon = results.dig("lon")
    
    {
      zip_code: zip_code,
      lat: lat,
      lon: lon
    }
  end
end