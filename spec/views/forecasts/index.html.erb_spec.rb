require 'rails_helper'

RSpec.describe "forecasts/index", type: :view do
  before(:each) do
    assign(:forecasts, [
      Forecast.create!(
        address: "Address",
        weather: "",
        zip_code: "Zip Code"
      ),
      Forecast.create!(
        address: "Address",
        weather: "",
        zip_code: "Zip Code"
      )
    ])
  end

  it "renders a list of forecasts" do
    render
    cell_selector = 'div>p'
    assert_select cell_selector, text: Regexp.new("Address".to_s), count: 2
    assert_select cell_selector, text: Regexp.new("".to_s), count: 2
    assert_select cell_selector, text: Regexp.new("Zip Code".to_s), count: 2
  end
end
