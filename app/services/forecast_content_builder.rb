require "ostruct"

class ForecastContentBuilder
  def self.call(forecast:)
    new(forecast).call
  end

  def initialize(forecast)
    @forecast = forecast
  end

  def call
    content = "The weather at #{@forecast.address} (#{@forecast.zip_code}) is currently "
    content += "#{current['conditions']} with a temperature of #{current['temp']}°F."

    days.each do |day|
      content += "\nDate: #{day['datetime']} - Max Temp: #{day['tempmax']}°F - Min Temp: #{day['tempmin']}°F" \
        " - Conditions: #{day['conditions']}"
    end

    if @forecast.forecast_at < 2.minutes.ago
      minutes_ago = ((Time.current - @forecast.forecast_at) / 60).to_i
      content += "\n(Note: This forecast was cached #{minutes_ago} minutes ago.)"
    end
    OpenStruct.new(content: content)
  end

  private

  def current
    @current ||= JSON.parse(@forecast.weather)["currentConditions"]
  end

  def days
    @days ||= JSON.parse(@forecast.weather)["days"]
  end
end
