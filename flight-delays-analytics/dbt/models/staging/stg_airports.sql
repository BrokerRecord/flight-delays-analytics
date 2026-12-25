select
    iata_code as airport_code,
    airport as airport_name,
    city,
    state,
    latitude::numeric(9, 5) as latitude,
    longitude::numeric(9, 5) as longitude
from {{ source('raw', 'airports') }}
