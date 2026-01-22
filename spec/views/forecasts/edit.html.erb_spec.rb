require 'rails_helper'

RSpec.describe "forecasts/edit", type: :view do
  let(:forecast) {
    Forecast.create!(
      address: "MyString",
      weather: "",
      zip_code: "MyString"
    )
  }

  before(:each) do
    assign(:forecast, forecast)
  end

  it "renders the edit forecast form" do
    render

    assert_select "form[action=?][method=?]", forecast_path(forecast), "post" do

      assert_select "input[name=?]", "forecast[address]"

      assert_select "input[name=?]", "forecast[weather]"

      assert_select "input[name=?]", "forecast[zip_code]"
    end
  end
end
