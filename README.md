# README

There are 3 sections to this document:
1. How to run the application
2. Coding assignment requirements
3. Additional discussion

Details are added to each section below
  
# How to run the application

## Ruby version
```
brucefailor@Bruces-MacBook-Pro forecaster % ruby -v
ruby 3.4.8 (2025-12-17 revision 995b59f666) +PRISM [arm64-darwin24]
```

## System dependencies
Two APIs are used.

[smartystreets](https://github.com/smartystreets/smartystreets-ruby-sdk) was used to (1) validate addresses and
(2) provide zip codes for input to the API that provides the weather data.

[visualcrossing](https://www.visualcrossing.com/account/) was used to obtain the weather data

## Configuration
ENV vars need to be made available to the app for the API calls to work.  I set them in my `.zshrc`
```
# ENV vars
export SMARTY_AUTH_ID="your-smarty-auth-id"
export SMARTY_AUTH_TOKEN="yourSmartyAuthToken"
export VC_KEY="yourVisualCrossingKey"
```


## Database creation
```
brucefailor@Bruces-MacBook-Pro forecaster % bundle exec rails db:create
Created database 'storage/development.sqlite3'
Created database 'storage/test.sqlite3'
```

## Database initialization
```
brucefailor@Bruces-MacBook-Pro forecaster % bundle exec rails db:migrate
== 20260121225006 CreateForecasts: migrating ==================================
-- create_table(:forecasts)
   -> 0.0008s
== 20260121225006 CreateForecasts: migrated (0.0008s) =========================

== 20260122035604 AddForecastAtToForecasts: migrating =========================
-- add_column(:forecasts, :forecast_at, :datetime)
   -> 0.0010s
== 20260122035604 AddForecastAtToForecasts: migrated (0.0010s) ================
```

## How to run the test suite
```
brucefailor@Bruces-MacBook-Pro forecaster % bundle exec rspec spec
***************.........................*.*

Pending: (Failures listed here are expected and do not affect your suite's status)

  1) ForecastsHelper add some examples to (or delete) /Users/brucefailor/projects/TEKsystems/forecaster/spec/helpers/forecasts_helper_spec.rb
     # Not yet implemented
     # ./spec/helpers/forecasts_helper_spec.rb:14
[...]
  17) forecasts/show renders attributes in <p>
     # Temporarily skipped with xit
     # ./spec/views/forecasts/show.html.erb_spec.rb:13


Finished in 1.04 seconds (files took 0.96466 seconds to load)
43 examples, 0 failures, 17 pending
```

## Services (job queues, cache servers, search engines, etc.)
The 2 APIs are described above under [System dependencies](https://github.com/bhfailor/forecaster/edit/main/README.md#system-dependencies)

## Deployment instructions
```
brucefailor@Bruces-MacBook-Pro forecaster % bundle exec rails s
=> Booting Puma
=> Rails 8.1.2 application starting in development
=> Run `bin/rails server --help` for more startup options
Puma starting in single mode...
* Puma version: 7.1.0 ("Neon Witch")
* Ruby version: ruby 3.4.8 (2025-12-17 revision 995b59f666) +PRISM [arm64-darwin24]
*  Min threads: 3
*  Max threads: 3
*  Environment: development
*          PID: 62489
* Listening on http://127.0.0.1:3000
* Listening on http://[::1]:3000
Use Ctrl-C to stop
```
then visit `http://localhost:3000/forecasts` in a browser

# Coding assignment requirements
These are the requirements that I tried to address with this app.
- [x] Ruby on Rails app
- [x] Accept an address as input -- assume a US address
- Display weather forecast details to the user in the UI
- [x] at minimum the current temperature
- bonus
- [x] retrieve high and low temperatures
- [x] retrieve extended forecast
- [x] cache the forecast details for 30 minute by zip code
- [x] display indicator if result is pulled from cache (e.g. when the forecast was last updated, X minutes ago)
- [x] README file giving system requirements in the repo
- [ ] 2-3 hours to complete (I took longer than this)
- [x] 72 hours of clock time
- [x] RSpec unit tests
- [x] Comments and documentation in the code as well as in the README

# Additional discussion
## Include Decomposition of objects in documentation and Naming Conventions
I basically encapsulated all the information in the `Forecast` model, e.g. the datetime that the weather measurement was made as 
`forecast_at`, the zip code of the weather measurement as `zip_code`, and the weather measurement content itself as `weather`.
I used a number of POROs to perform different tasks as indicated by their names
- `forecast_content_builder.rb`  Build the weather content for the UI
- `forecast_finder_or_creator.rb`  Either identify and existing record that matches the zip code or create a new one
- `forecast_remover.rb`  Remove records for which the weather content is over 30 minutes old, i.e. stale
- `weather_getter.rb`  Pull weather data for a zip code from the API
- `zip_code_getter.rb`  Validate and address and pull the corresponding zip code from the API
  
## Design patterns and Encapsulation
As stated above used POROs to perform specific actions.  Also passed a single instance variable to the UI.

## Scalability considerations
Conserve db size by removing stale records and reusing records if the zip code matches.  This also reduces the
number of API calls.

## Code Re-Use
Used the scaffold command to generate the `Forecast` model, controller, views, and specs.  Then adapted the generated
code for the specific workflow that was needed.

## What next?
What other improvments might be made?

### RSpec tests expanded
- Use the `VCR` gem for recording and playing back API responses
- end-to-end system tests

### Industry Best Practices 
- develop on the same hardware used in production, e.g. AWS Lightsail
- testing in production-like environment with compiled assets and caching (that comes with rails)

### Ensure live deployments are robust and resilient to breakages
- deploy Honeybadger or an equivalent to capture and report errors in real time
- deploy New Relic or equivalent to track health, e.g. see which db queries are taking the longest
