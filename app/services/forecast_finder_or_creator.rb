class ForecastFinderOrCreator
  def self.call(address:)
    new(address: address).call
  end

  def initialize(address:)
    @address = address
  end

  def call
    ForecastRemover.call

    if existing_forecast = Forecast.find_by(address: @address)
      return success(existing_forecast)
    end

    zip_code_result = ZipCodeGetter.call(address: @address)
    return failure(zip_code_result.errors) unless zip_code_result.succeeded?

    if existing_forecast = Forecast.find_by(zip_code: zip_code_result.zip_code)
      return success(duplicate_of existing_forecast)
    end

    weather_result = WeatherGetter.call(zip_code: zip_code_result.zip_code)
    return failure(weather_result.errors) unless weather_result.succeeded?

    forecast = Forecast.find_or_create_by(
      address: @address,
      zip_code: zip_code_result.zip_code,
      weather: weather_result.weather_data,
      forecast_at: Time.current
    )

    success(forecast)
  end

  private

  def success(forecast)
    OpenStruct.new(succeeded?: true, forecast: forecast, errors: [])
  end

  def failure(errors)
    OpenStruct.new(succeeded?: false, forecast: nil, errors: errors)
  end

  def duplicate_of(forecast)
    Forecast.create!(
      address: @address,
      zip_code: forecast.zip_code,
      weather: forecast.weather,
      forecast_at: forecast.forecast_at
    )
  end
end
