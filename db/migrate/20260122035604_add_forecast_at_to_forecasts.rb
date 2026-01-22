class AddForecastAtToForecasts < ActiveRecord::Migration[8.1]
  def change
    add_column :forecasts, :forecast_at, :datetime
  end
end
