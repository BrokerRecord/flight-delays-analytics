-- Alerte si un aéroport d'octobre est identifié avec moins de 80 % des votes : à vérifier à la main.
{{ config(severity='warn') }}
select * from {{ ref('int_airport_id_map') }} where vote_share < 0.8
