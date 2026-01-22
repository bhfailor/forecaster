require 'rails_helper'

RSpec.describe WeatherGetter, type: :service do
  describe '.call' do
    let(:service) { described_class.call(zip_code: zip_code) }
    let(:zip_code) { 83404 }

    it 'fetches weather data for a valid zip code' do
      expect(service.succeeded?).to be true
      expect(service.weather_data).to_not be_nil
      expect(service.errors).to_not be_present
    end

    context 'when an invalid zip code is provided' do
      let(:zip_code) { 'Foo' }

      it 'raises an error for an invalid zip code' do
        expect(service.succeeded?).to be false
        expect(service.weather_data).to be_nil
        expect(service.errors).to be_present
      end
    end
  end
end
