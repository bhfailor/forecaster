require "ostruct"

class ZipCodeGetter
  def self.call(address:)
    new(address).call
  end

  def initialize(address)
    @address = address
    @id = ENV["SMARTY_AUTH_ID"]
    @token = ENV["SMARTY_AUTH_TOKEN"]
    @errors = []
  end

  def call
    credentials = SmartyStreets::StaticCredentials.new(@id, @token)
    client = SmartyStreets::ClientBuilder.new(credentials).build_us_street_api_client

    lookup = SmartyStreets::USStreet::Lookup.new
    lookup.street = @address
    lookup.candidates = 1
    # Allow a lenient match to get the closest possible result
    lookup.match = SmartyStreets::USStreet::MatchType::INVALID

    begin
      client.send_lookup(lookup)
      result = lookup.result.first
      if result && result.components.zipcode
        @zip_code =  result.components.zipcode
        @succeeded = true
      else
        @zip_code = nil
        @errors << "Error fetching zip code for address: #{@address}"
        @succeeded = false
      end
      OpenStruct.new(succeeded?: @succeeded, zip_code: @zip_code, errors: @errors)
    rescue SmartyStreets::SmartyError => e
      Rails.logger.error("SmartyStreets error: #{e.message}")
      nil
    end
  end
end
