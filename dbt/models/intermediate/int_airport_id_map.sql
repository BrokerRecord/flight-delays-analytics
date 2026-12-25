-- En octobre 2015, les aéroports sont codés par un nombre (ex. 12478) au lieu du code IATA (JFK).
-- On retrouve le code IATA avec les données elles-mêmes : le même vol (compagnie, numéro,
-- distance, heure proche) existe en septembre et en novembre avec le vrai code.
-- Chaque correspondance est un "vote" ; le code qui reçoit le plus de votes gagne.
with endpoints as (
    select airline_code, flight_number, distance_miles, scheduled_departure_min,
           flight_date, 'origin' as side, origin_raw as code
    from {{ ref('stg_flights') }}
    where extract(month from flight_date) in (9, 10, 11)
    union all
    select airline_code, flight_number, distance_miles, scheduled_departure_min,
           flight_date, 'destination', destination_raw
    from {{ ref('stg_flights') }}
    where extract(month from flight_date) in (9, 10, 11)
),

grouped as (
    select airline_code, flight_number, distance_miles, scheduled_departure_min, side, code,
           code ~ '^[0-9]+$' as is_numeric_id, count(*) as n
    from endpoints
    group by 1, 2, 3, 4, 5, 6
),

votes as (
    select o.code as airport_id, r.code as airport_code, sum(least(o.n, r.n)) as votes
    from grouped o
    join grouped r
      on r.airline_code = o.airline_code
     and r.flight_number = o.flight_number
     and r.distance_miles = o.distance_miles
     and r.side = o.side
     and abs(r.scheduled_departure_min - o.scheduled_departure_min) <= 60
    where o.is_numeric_id and not r.is_numeric_id
    group by 1, 2
),

ranked as (
    select *,
           votes / sum(votes) over (partition by airport_id) as vote_share,
           row_number() over (partition by airport_id order by votes desc, airport_code) as rn
    from votes
)

select airport_id, airport_code, votes, round(vote_share, 4) as vote_share
from ranked
where rn = 1 and vote_share > 0.5
