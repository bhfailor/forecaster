require 'rails_helper'

RSpec.describe ForecastRemover, type: :service do
  describe '.call' do
    let(:service) { described_class }

    before do
      Forecast.delete_all
    end

    context 'when forecasts are older than 30 minutes' do
      it 'destroys forecasts with forecast column value greater than 30 minutes in the past' do
        old_forecast = Forecast.create!(forecast_at: 35.minutes.ago)
        expect { service.call }.to change { Forecast.count }.by(-1)
        expect { old_forecast.reload }.to raise_error(ActiveRecord::RecordNotFound)
      end

      it 'destroys multiple old forecasts' do
        Forecast.create!(forecast_at: 40.minutes.ago)
        Forecast.create!(forecast_at: 50.minutes.ago)
        expect { service.call }.to change { Forecast.count }.by(-2)
      end
    end

    context 'when forecasts are within 30 minutes' do
      it 'does not destroy recent forecasts' do
        recent_forecast = Forecast.create!(forecast_at: 20.minutes.ago)
        expect { service.call }.not_to change { Forecast.count }
        expect(recent_forecast.reload).to be_present
      end

      it 'does not destroy forecasts exactly 30 minutes old' do
        freeze_time do
          borderline_forecast = Forecast.create!(forecast_at: 30.minutes.ago)
          expect { service.call }.not_to change { Forecast.count }
          expect(borderline_forecast.reload).to be_present
        end
      end
    end

    context 'with mixed forecasts' do
      it 'only destroys old forecasts and keeps recent ones' do
        Forecast.create!(forecast_at: 45.minutes.ago)
        recent = Forecast.create!(forecast_at: 15.minutes.ago)
        expect { service.call }.to change { Forecast.count }.by(-1)
        expect(recent.reload).to be_present
      end
    end
  end
end
