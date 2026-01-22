class ForecastsController < ApplicationController
  def new
  end

  def create
    @address = params[:address].to_s.strip

    @location = fetch_location
    return render :new if @location.nil?

    @forecast = fetch_forecast
    return render :new if @forecast.nil?

    render :new
  end

  private

  def fetch_location
    GeocodingService.call(@address)
  rescue StandardError => e
    Rails.logger.error("Geocoding failed for '#{@address}': #{e.message}")
    flash.now[:alert] = "Could not find address '#{@address}'"
    nil
  end

  def fetch_forecast
    WeatherService.call(@location)
  rescue StandardError => e
    Rails.logger.error("WeatherService failed for '#{@location[:zip_code]}': #{e.message}")
    flash.now[:alert] = "Forecast unavailable at this time for '#{@address}'"
    nil
  end
end