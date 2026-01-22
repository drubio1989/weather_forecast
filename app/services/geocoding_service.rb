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
    results = fetch_geocoding
    return nil if results.blank?

    extract_location(results.first)
  end
  
  private
  
  def fetch_geocoding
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

    return nil unless response.is_a?(Net::HTTPSuccess)

    JSON.parse(response.body)
  end
  
   def extract_location(result)
    {
      zip_code: result.dig("address", "postcode")&.split("-")&.first,
      lat: result.dig("lat"),
      lon: result.dig("lon")
    }
  end
end