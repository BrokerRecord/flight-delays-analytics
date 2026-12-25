select iata_code as airline_code, airline as airline_name
from {{ source('raw', 'airlines') }}
