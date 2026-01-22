# README

Weather Forecast App

A simple Ruby on Rails application that retrieves and displays current weather information for a user-provided address. The app uses geocoding to translate addresses into geographic coordinates and fetches live weather data with intelligent caching to reduce redundant API calls.


Features

Accepts a free-form U.S. address as input

Geocodes the address to latitude / longitude using OpenStreetMap Nominatim

Retrieves current temperature, daily high, and daily low from OpenWeather

Caches weather results by ZIP code for 30 minutes

Indicates whether results were served from cache or live data

Graceful error handling for invalid addresses or API failures

-------------------------------------------------------------

## Instructions

git clone <repository-url>
cd weather_forecast

bundle install

rails credentials:edit

openweather:
  api_key: YOUR_API_KEY


rails server
