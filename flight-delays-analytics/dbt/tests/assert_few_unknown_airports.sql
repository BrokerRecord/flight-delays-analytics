-- Alerte si plus de 0,5 % des vols ont un aéroport non identifié.
{{ config(severity='warn') }}
select avg((origin_code = 'UNK' or destination_code = 'UNK')::int) as unknown_share
from {{ ref('fct_flights') }}
having avg((origin_code = 'UNK' or destination_code = 'UNK')::int) > 0.005
