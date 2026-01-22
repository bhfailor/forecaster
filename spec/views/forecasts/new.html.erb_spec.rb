require 'rails_helper'

RSpec.describe "forecasts/new", type: :view do
  before(:each) do
    assign(:forecast, Forecast.new(
      address: "MyString",
      weather: "",
      zip_code: "MyString"
    ))
  end

  it "renders new forecast form" do
    render

    assert_select "form[action=?][method=?]", forecasts_path, "post" do

      assert_select "input[name=?]", "forecast[address]"

      assert_select "input[name=?]", "forecast[weather]"

      assert_select "input[name=?]", "forecast[zip_code]"
    end
  end
end
