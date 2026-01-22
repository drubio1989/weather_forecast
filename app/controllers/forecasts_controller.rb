class ForecastsController < ApplicationController
  def new
  end
  
  def create
    address = params[:address]
    
    location = GeocodingService.call(address)
    
    if location.nil?
      flash.now[:alert] = "Could not find address"
      return render :new
    end
    
    @forecast = WeatherService.call(location)
    @zip_code = location[:zip_code]
    @address = address
    
    render :new
  end
end
