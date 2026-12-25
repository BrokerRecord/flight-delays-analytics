-- Le nombre de vols doit être identique dans le fichier brut et dans la table finale.
select r.n as raw_rows, f.n as fact_rows
from (select count(*) as n from {{ source('raw', 'flights') }}) r
cross join (select count(*) as n from {{ ref('fct_flights') }}) f
where r.n <> f.n
