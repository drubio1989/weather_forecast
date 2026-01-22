class ForecastsController < ApplicationController
  def new
  end

  def create
    @address = params[:address]

    @location = fetch_location
    
    if @location.nil?
      flash.now[:alert] = "Could not find address '#{@address}'"
      return render :new
    end

  
    @forecast = fetch_forecast
    if @forecast.nil?
      flash.now[:alert] = "Forecast unavailable at this time for '#{@address}'"
      return render :new
    end
    
    render :new
  end

  private

  def fetch_location
    GeocodingService.call(@address)
  rescue StandardError => e
    Rails.logger.error("Geocoding failed for '#{@address}': #{e.message}")
    nil
  end

  def fetch_forecast
    WeatherService.call(@location)
  rescue StandardError => e
    Rails.logger.error("WeatherService failed for '#{@location[:zip_code]}': #{e.message}")
    nil
  end
end