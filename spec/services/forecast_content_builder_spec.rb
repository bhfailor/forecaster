require 'rails_helper'

RSpec.describe ForecastContentBuilder, type: :service do
  fixtures :forecasts
  describe '.call' do
    let(:current_time) do
      utc_zone = ActiveSupport::TimeZone.new("UTC")
      utc_zone.parse("2024-06-01 12:00:00")
    end
    let(:forecast) { forecasts.first }
    let(:service) { described_class.call(forecast: forecast) }

    before do
      freeze_time(current_time)
    end
    after { unfreeze_time }

    it 'builds the correct content for the forecast' do
      forecast.forecast_at = current_time
      expected_content =
        "The weather at 263 E 14th St, Idaho Falls, ID (83404) is currently Overcast with a temperature of 19.0°F." \
        "\nDate: 2026-01-22 - Max Temp: 31.9°F - Min Temp: 12.0°F - Conditions: Partially cloudy" \
        "\nDate: 2026-01-23 - Max Temp: 31.0°F - Min Temp: 18.0°F - Conditions: Partially cloudy" \
        "\nDate: 2026-01-24 - Max Temp: 26.0°F - Min Temp: 11.0°F - Conditions: Clear" \
        "\nDate: 2026-01-25 - Max Temp: 27.9°F - Min Temp: 13.4°F - Conditions: Partially cloudy" \
        "\nDate: 2026-01-26 - Max Temp: 31.9°F - Min Temp: 16.8°F - Conditions: Partially cloudy" \
        "\nDate: 2026-01-27 - Max Temp: 34.2°F - Min Temp: 22.9°F - Conditions: Partially cloudy" \
        "\nDate: 2026-01-28 - Max Temp: 36.9°F - Min Temp: 25.1°F - Conditions: Partially cloudy" \
        "\nDate: 2026-01-29 - Max Temp: 37.5°F - Min Temp: 25.8°F - Conditions: Partially cloudy" \
        "\nDate: 2026-01-30 - Max Temp: 34.2°F - Min Temp: 22.0°F - Conditions: Partially cloudy" \
        "\nDate: 2026-01-31 - Max Temp: 31.2°F - Min Temp: 25.4°F - Conditions: Partially cloudy" \
        "\nDate: 2026-02-01 - Max Temp: 37.5°F - Min Temp: 25.4°F - Conditions: Partially cloudy" \
        "\nDate: 2026-02-02 - Max Temp: 38.0°F - Min Temp: 24.9°F - Conditions: Partially cloudy" \
        "\nDate: 2026-02-03 - Max Temp: 40.0°F - Min Temp: 25.1°F - Conditions: Clear" \
        "\nDate: 2026-02-04 - Max Temp: 40.4°F - Min Temp: 26.0°F - Conditions: Clear" \
        "\nDate: 2026-02-05 - Max Temp: 38.4°F - Min Temp: 27.9°F - Conditions: Partially cloudy"
      expect(service.content).to eq(expected_content)
    end

    it "reports caching when forecast is older than 2 minutes" do
      forecast.forecast_at = current_time - 3.minutes
       expected_content =
        "The weather at 263 E 14th St, Idaho Falls, ID (83404) is currently Overcast with a " \
        "temperature of 19.0°F." \
        "\nDate: 2026-01-22 - Max Temp: 31.9°F - Min Temp: 12.0°F - Conditions: Partially cloudy" \
        "\nDate: 2026-01-23 - Max Temp: 31.0°F - Min Temp: 18.0°F - Conditions: Partially cloudy" \
        "\nDate: 2026-01-24 - Max Temp: 26.0°F - Min Temp: 11.0°F - Conditions: Clear" \
        "\nDate: 2026-01-25 - Max Temp: 27.9°F - Min Temp: 13.4°F - Conditions: Partially cloudy" \
        "\nDate: 2026-01-26 - Max Temp: 31.9°F - Min Temp: 16.8°F - Conditions: Partially cloudy" \
        "\nDate: 2026-01-27 - Max Temp: 34.2°F - Min Temp: 22.9°F - Conditions: Partially cloudy" \
        "\nDate: 2026-01-28 - Max Temp: 36.9°F - Min Temp: 25.1°F - Conditions: Partially cloudy" \
        "\nDate: 2026-01-29 - Max Temp: 37.5°F - Min Temp: 25.8°F - Conditions: Partially cloudy" \
        "\nDate: 2026-01-30 - Max Temp: 34.2°F - Min Temp: 22.0°F - Conditions: Partially cloudy" \
        "\nDate: 2026-01-31 - Max Temp: 31.2°F - Min Temp: 25.4°F - Conditions: Partially cloudy" \
        "\nDate: 2026-02-01 - Max Temp: 37.5°F - Min Temp: 25.4°F - Conditions: Partially cloudy" \
        "\nDate: 2026-02-02 - Max Temp: 38.0°F - Min Temp: 24.9°F - Conditions: Partially cloudy" \
        "\nDate: 2026-02-03 - Max Temp: 40.0°F - Min Temp: 25.1°F - Conditions: Clear" \
        "\nDate: 2026-02-04 - Max Temp: 40.4°F - Min Temp: 26.0°F - Conditions: Clear" \
        "\nDate: 2026-02-05 - Max Temp: 38.4°F - Min Temp: 27.9°F - Conditions: Partially cloudy" \
        "\n(Note: This forecast was cached 3 minutes ago.)"
      expect(service.content).to eq(expected_content)
    end
  end
end
