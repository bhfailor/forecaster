require 'rails_helper'

RSpec.describe ZipCodeGetter, type: :service do
  describe '.call' do
    let(:service) { described_class.call(address: address) }
    let(:address) { '1600 Amphitheatre Parkway, Mountain View, CA' }

    it 'fetches zip code for a valid address' do
      expect(service.succeeded?).to be true
      expect(service.zip_code).to eq('94043')
      expect(service.errors).to_not be_present
    end

    context 'when an invalid address is provided' do
      let(:address) { 'Foo Bar Baz' }

      it 'raises an error for an invalid address' do
        expect(service.succeeded?).to be false
        expect(service.zip_code).to be_nil
        expect(service.errors).to be_present
      end
    end
  end
end
