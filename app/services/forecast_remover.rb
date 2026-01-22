class ForecastRemover
  def self.call
    new.call
  end

  def call
    Forecast.where("forecast_at < ?", 30.minutes.ago).delete_all
  end
end
