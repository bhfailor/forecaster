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
        "The weather at 263 E 14th St, Idaho Falls, ID (83404) is currently Overcast with a temperature of 19.0°F."
      expect(service.content).to eq(expected_content)
    end

    it "reports caching when forecast is older than 2 minutes" do
      forecast.forecast_at = current_time - 3.minutes
       expected_content =
        "The weather at 263 E 14th St, Idaho Falls, ID (83404) is currently Overcast with a " \
        "temperature of 19.0°F.\n(Note: This forecast was cached 3 minutes ago.)"
      expect(service.content).to eq(expected_content)
    end
  end
end
