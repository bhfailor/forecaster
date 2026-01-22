json.extract! forecast, :id, :address, :weather, :zip_code, :created_at, :updated_at
json.url forecast_url(forecast, format: :json)
