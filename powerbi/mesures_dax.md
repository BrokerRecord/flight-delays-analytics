# DAX Measures

## 1. Connection

Power BI Desktop > **Get data** > **PostgreSQL database**

* Server: `localhost:5434`
* Database: `flights`
* Mode: **Import**
* Username and password: `flights` / `flights` (**Database** tab)

Tables to select in the `marts` schema: `fct_flights`, `dim_airline`, `dim_airport`, `dim_date`.

In Power Query, duplicate `dim_airport` and rename the two tables:
`Origin Airport` and `Destination Airport`. Also remove the `flight_id` column from `fct_flights`:
it isn't used in the report and takes up a lot of space.

## 2. Relationships (all one-to-many, single-direction filtering)

| Dimension | Fact table |
| --- | --- |
| `dim_date[date_day]` | `fct_flights[flight_date]` |
| `dim_airline[airline_code]` | `fct_flights[airline_code]` |
| `Origin Airport[airport_code]` | `fct_flights[origin_code]` |
| `Destination Airport[airport_code]` | `fct_flights[destination_code]` |

* Mark `dim_date` as a date table.
* Sort `month_name` by `month_number`, and `weekday_name` by `weekday_number`.
* Assign `latitude` and `longitude` to their matching Data Categories.

## 3. Measures

Create them one by one. If Power BI rejects commas, replace them with semicolons.

```dax
Flights = COUNTROWS ( fct_flights )

Cancelled Flights = SUM ( fct_flights[is_cancelled] )

Cancellation Rate = DIVIDE ( [Cancelled Flights], [Flights] )

Delayed Flights = SUM ( fct_flights[is_delayed] )

-- Cancelled or diverted flights have no measured delay: AVERAGE ignores them.
Delay Rate = AVERAGE ( fct_flights[is_delayed] )

On-Time Performance = 1 - [Delay Rate]

Average Delay of Delayed Flights (min) =
CALCULATE ( AVERAGE ( fct_flights[arrival_delay_min] ), fct_flights[is_delayed] = 1 )

Previous Month Delay Rate =
CALCULATE ( [Delay Rate], DATEADD ( dim_date[date_day], -1, MONTH ) )

Delay Change (points) =
IF (
    NOT ISBLANK ( [Previous Month Delay Rate] ),
    ( [Delay Rate] - [Previous Month Delay Rate] ) * 100
)

Variance vs. Average (points) =
( [Delay Rate] - CALCULATE ( [Delay Rate], ALL ( dim_airline ) ) ) * 100

```

### Delay Causes (in minutes)

```dax
Carrier = SUM ( fct_flights[airline_delay_min] )

Late Aircraft = SUM ( fct_flights[late_aircraft_delay_min] )

Air System = SUM ( fct_flights[air_system_delay_min] )

Weather = SUM ( fct_flights[weather_delay_min] )

Security = SUM ( fct_flights[security_delay_min] )

Explained Delay Minutes =
[Carrier] + [Late Aircraft] + [Air System] + [Weather] + [Security]

Late Aircraft Share = DIVIDE ( [Late Aircraft], [Explained Delay Minutes] )

```

## 4. Report Pages

| Page | Visuals |
| --- | --- |
| **1. Overview** | 4 cards (Flights, On-Time Performance, Cancellation Rate, Average Delay), line chart of Delay Rate by month, bar chart by airline |
| **2. Airports and Routes** | Map (size = Flights, color = Delay Rate), top 10 airports, routes table |
| **3. Causes** | Bar chart of the 5 causes, causes by airline in 100% stacked bars, cancellations by reason |
| **4. When to Fly?** | Day × hour matrix colored by Delay Rate, bar chart by month |

For airport and route rankings, add a filter on `Flights` (for example, at least 1,000):
otherwise very small airports end up at the top by chance.