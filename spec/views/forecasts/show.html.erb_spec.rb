require 'rails_helper'

RSpec.describe "forecasts/show", type: :view do
  before(:each) do
    assign(:forecast, Forecast.create!(
      address: "Address",
      weather: "",
      zip_code: "Zip Code"
    ))
  end

  # TODO: Update this test based on changes to the show view
  xit "renders attributes in <p>" do
    render
    expect(rendered).to match(/Address/)
    expect(rendered).to match(//)
    expect(rendered).to match(/Zip Code/)
  end
end
