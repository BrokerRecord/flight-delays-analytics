select airport_code, airport_name, city, state, latitude, longitude
from {{ ref('stg_airports') }}
union all
-- Pour les vols dont l'aéroport n'a pas pu être identifié.
select 'UNK', 'Aéroport inconnu', null, null, null, null
