class ForecastsController < ApplicationController
  def new
  end
  
  def create
    address = params[:address]
    
    zip_code = GeocodingService.call(address)
    
    if zip_code.blank?
      flash.now[:alert] = "Unable to retrieve valid zip code for #{address}"
      return render :new
    end
    
    puts "Here is the zip_code:#{zip_code}"
    
    
  end
end
