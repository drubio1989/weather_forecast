require "net/http"
require "json"

class GeocodingService
  NOMINATIM_API_URL = "https://nominatim.openstreetmap.org/search".freeze
  
  def initialize(address)
    @address = address
  end
  
  def self.call(address)
    new(address)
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
    
    response = Net::HTTP.get_response(uri)
    results = JSON.parse(res.body) if results.is_a?(Net::HTTPSuccess)
    
    zip_code = results.dig(:address, :postcode)
  end
end