class CreateForecasts < ActiveRecord::Migration[8.1]
  def change
    create_table :forecasts do |t|
      t.string :address
      t.json :weather
      t.string :zip_code

      t.timestamps
    end
  end
end
