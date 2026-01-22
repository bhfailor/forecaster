require 'rails_helper'

RSpec.describe ForecastFinderOrCreator, type: :service do
  describe '.call' do
    let(:service) { described_class.call(address: address) }
    let(:address) { '1600 Amphitheatre Parkway, Mountain View, CA' }

    it 'finds or creates a forecast for a valid address' do
      expect(ForecastRemover).to receive(:call).and_call_original
      allow(ZipCodeGetter).to receive(:call).with(address: address) do
        OpenStruct.new(succeeded?: true, zip_code: '94043', errors: [])
      end
      allow(WeatherGetter).to receive(:call).with(zip_code: '94043') do
        OpenStruct.new(succeeded?: true, weather_data: 'Sunny', errors: [])
      end
      expect(service.succeeded?).to be true
      expect(service.forecast).to be_a(Forecast)
      expect(service.errors).to_not be_present
    end

    context 'when an invalid address is provided' do
      let(:address) { 'Foo Bar Baz' }

      it 'raises an error for an invalid address' do
        expect(ForecastRemover).to receive(:call).and_call_original
        allow(ZipCodeGetter).to receive(:call).with(address: address) do
          OpenStruct.new(succeeded?: false, zip_code: nil, errors: [ 'Invalid address' ])
        end
        expect(WeatherGetter).to_not receive(:call)
        expect(service.succeeded?).to be false
        expect(service.forecast).to be_nil
        expect(service.errors).to be_present
      end
    end

    context 'when weather data cannot be fetched' do
      it 'raises an error when weather data cannot be fetched' do
        expect(ForecastRemover).to receive(:call).and_call_original
        allow(ZipCodeGetter).to receive(:call).with(address: address) do
          OpenStruct.new(succeeded?: true, zip_code: '94043', errors: [])
        end
        allow(WeatherGetter).to receive(:call).with(zip_code: '94043') do
          OpenStruct.new(succeeded?: false, weather_data: nil, errors: [ 'Weather service unavailable' ])
        end
        expect(service.succeeded?).to be false
        expect(service.forecast).to be_nil
        expect(service.errors).to be_present
      end
    end

    context 'when a forecast for the address already exists' do
      before { freeze_time }
      after { unfreeze_time }

      let!(:existing_forecast) do
        Forecast.create!(
          address: address,
          zip_code: '94043',
          weather: 'Cloudy',
          forecast_at: 15.minutes.ago
        )
      end

      it 'finds or creates a forecast for a valid address' do
        expect(ForecastRemover).to receive(:call).and_call_original
        expect(ZipCodeGetter).to_not receive(:call)
        expect(WeatherGetter).to_not receive(:call)
        expect(service.succeeded?).to be true
        expect(service.forecast).to be_a(Forecast)
        expect(service.forecast).to eq(existing_forecast)
        expect(service.errors).to_not be_present
      end
    end

    context 'when a forecast for the zip code already exists' do
      before { freeze_time }
      after { unfreeze_time }

      let!(:existing_forecast) do
        Forecast.create!(
          address: 'Some other address',
          zip_code: '94043',
          weather: 'Cloudy',
          forecast_at: 15.minutes.ago
        )
      end

      it 'finds or creates a forecast for a valid address' do
        expect(ForecastRemover).to receive(:call).and_call_original
        expect(ZipCodeGetter).to receive(:call) do
          OpenStruct.new(succeeded?: true, zip_code: '94043', errors: [])
        end
        expect(WeatherGetter).to_not receive(:call)
        expect(service.succeeded?).to be true
        expect(service.forecast).to be_a(Forecast)
        newly_created_forecast = service.forecast
        expect(newly_created_forecast.address).to eq(address)
        expect(newly_created_forecast.zip_code).to eq(existing_forecast.zip_code)
        expect(newly_created_forecast.weather).to eq(existing_forecast.weather)
        expect(newly_created_forecast.forecast_at).to eq(existing_forecast.forecast_at)
        expect(service.forecast.id).to_not eq(existing_forecast.id)
        expect(service.errors).to_not be_present
      end
    end
  end
end
