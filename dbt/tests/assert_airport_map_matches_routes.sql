-- Contrôle indépendant des votes : avec le bon code, un trajet d'octobre (départ, arrivée, distance)
-- doit aussi exister les autres mois. Alerte si c'est le cas pour moins de 90 % des vols d'un aéroport.
{{ config(severity='warn') }}

with known_routes as (
    select distinct origin_code, destination_code, distance_miles
    from {{ ref('fct_flights') }}
    where extract(month from flight_date) <> 10
),

october as (
    select f.origin_code, f.destination_code, (k.origin_code is not null)::int as is_confirmed
    from {{ ref('fct_flights') }} f
    left join known_routes k using (origin_code, destination_code, distance_miles)
    where extract(month from f.flight_date) = 10
),

by_airport as (
    select origin_code as airport_code, is_confirmed from october
    union all
    select destination_code, is_confirmed from october
)

select m.airport_id, m.airport_code, m.vote_share, count(*) as flights,
       round(100 * avg(b.is_confirmed), 1) as confirmed_pct
from {{ ref('int_airport_id_map') }} m
join by_airport b using (airport_code)
group by 1, 2, 3
having avg(b.is_confirmed) < 0.9
