class ForecastsController < ApplicationController
  def new
  end
  
  def create
    address = params[:address]
    
    location = GeocodingService.call(address)
    forecast = WeatherService.call(location)   
  end
end
