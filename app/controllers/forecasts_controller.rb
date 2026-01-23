class ForecastsController < ApplicationController
  WORKING_ADDRESS = "263 E 14th St, Idaho Falls, ID"

  before_action :set_forecast, only: %i[ show ]

  # GET /forecasts or /forecasts.json
  def index
    redirect_to_show_page
  end

  # GET /forecasts/1 or /forecasts/1.json
  def show
    @content = ::ForecastContentBuilder.call(forecast: @forecast).content
  end

  # GET /forecasts/new
  def new
    redirect_to_show_page
  end

  # GET /forecasts/1/edit
  def edit
    redirect_to_show_page
  end

  # POST /forecasts or /forecasts.json
  def create
    result = ForecastFinderOrCreator.call(address: forecast_params[:address])

    respond_to do |format|
      if result.succeeded?
        @forecast = result.forecast
        format.html { redirect_to @forecast, notice: "Forecast was successfully found or created." }
        format.json { render :show, status: :created, location: @forecast }
      else
        @forecast = Forecast.last
        format.html { redirect_to @forecast, notice: "Forecast was not found or created: #{result.errors.join(', ')}" }
        format.json { render json: result.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /forecasts/1 or /forecasts/1.json
  def update
    redirect_to_show_page
  end

  # DELETE /forecasts/1 or /forecasts/1.json
  def destroy
    redirect_to_show_page
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_forecast
      @forecast = Forecast.find_by(id: params.expect(:id)) ||
        ForecastFinderOrCreator.call(address: WORKING_ADDRESS).forecast
    end

    # Only allow a list of trusted parameters through.
    def forecast_params
      params.expect(forecast: [ :address, :weather, :zip_code ])
    end

    def redirect_to_show_page
      @forecast = Forecast.last ||
        ForecastFinderOrCreator.call(address: WORKING_ADDRESS).forecast
      respond_to do |format|
        format.html { redirect_to @forecast, notice: "Last forecast" }
        format.json { render :show, location: @forecast }
      end
    end
end
