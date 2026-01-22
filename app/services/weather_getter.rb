require "ostruct"

class WeatherGetter
  class ZipCodeNotFoundError < StandardError; end

  def self.call(zip_code:)
    new(zip_code).call
  end

  def initialize(zip_code)
    @location = zip_code.to_s
    @api_key =  ENV["VC_KEY"]
    @unit_group = "us"
    @content_type = "json"
    @errors = []
  end

  def call
    url = URI("https://weather.visualcrossing.com/VisualCrossingWebServices/rest/services" \
    "/timeline/#{@location}?unitGroup=#{@unit_group}&contentType=#{@content_type}&key=#{@api_key}")
    http = Net::HTTP.new(url.host, url.port)
    http.use_ssl = true
    http.verify_mode = OpenSSL::SSL::VERIFY_PEER
    request = Net::HTTP::Get.new(url)
    response = http.request(request)
    if response.code.to_i ==  200
      weather_data = response.read_body
      succeeded = true
    else
      @errors << "Error fetching weather data: #{response.code} - #{response.message}"
      succeeded = false
    end
    OpenStruct.new(succeeded?: succeeded, weather_data: weather_data, errors: @errors)
  end
end
