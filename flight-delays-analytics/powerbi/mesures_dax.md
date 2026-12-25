# Mesures DAX

## 1. Connexion

Power BI Desktop > **Obtenir les données** > **Base de données PostgreSQL**

- Serveur : `localhost:5434`
- Base de données : `flights`
- Mode : **Importer**
- Utilisateur et mot de passe : `flights` / `flights` (onglet **Base de données**)

Tables à cocher dans le schéma `marts` : `fct_flights`, `dim_airline`, `dim_airport`, `dim_date`.

Dans Power Query, dupliquez `dim_airport` et renommez les deux tables :
`Origin Airport` et `Destination Airport`. Supprimez aussi la colonne `flight_id` de `fct_flights` :
elle ne sert pas dans le rapport et prend beaucoup de place.

## 2. Relations (toutes de 1 à plusieurs, filtrage unidirectionnel)

| Dimension | Table de faits |
|---|---|
| `dim_date[date_day]` | `fct_flights[flight_date]` |
| `dim_airline[airline_code]` | `fct_flights[airline_code]` |
| `Origin Airport[airport_code]` | `fct_flights[origin_code]` |
| `Destination Airport[airport_code]` | `fct_flights[destination_code]` |

- Marquez `dim_date` comme table de dates.
- Triez `month_name` par `month_number`, et `weekday_name` par `weekday_number`.
- Classez `latitude` et `longitude` dans les catégories de données du même nom.

## 3. Mesures

Créez-les une par une. Si Power BI refuse les virgules, remplacez-les par des points-virgules.

```dax
Vols = COUNTROWS ( fct_flights )

Vols annulés = SUM ( fct_flights[is_cancelled] )

Taux d'annulation = DIVIDE ( [Vols annulés], [Vols] )

Vols en retard = SUM ( fct_flights[is_delayed] )

-- Les vols annulés ou déroutés n'ont pas de retard mesuré : AVERAGE les ignore.
Taux de retard = AVERAGE ( fct_flights[is_delayed] )

Ponctualité = 1 - [Taux de retard]

Retard moyen des vols en retard (min) =
CALCULATE ( AVERAGE ( fct_flights[arrival_delay_min] ), fct_flights[is_delayed] = 1 )

Taux de retard mois précédent =
CALCULATE ( [Taux de retard], DATEADD ( dim_date[date_day], -1, MONTH ) )

Évolution du retard (points) =
IF (
    NOT ISBLANK ( [Taux de retard mois précédent] ),
    ( [Taux de retard] - [Taux de retard mois précédent] ) * 100
)

Écart à la moyenne (points) =
( [Taux de retard] - CALCULATE ( [Taux de retard], ALL ( dim_airline ) ) ) * 100
```

### Causes de retard (en minutes)

```dax
Compagnie = SUM ( fct_flights[airline_delay_min] )

Avion en retard = SUM ( fct_flights[late_aircraft_delay_min] )

Trafic aérien = SUM ( fct_flights[air_system_delay_min] )

Météo = SUM ( fct_flights[weather_delay_min] )

Sécurité = SUM ( fct_flights[security_delay_min] )

Minutes de retard expliquées =
[Compagnie] + [Avion en retard] + [Trafic aérien] + [Météo] + [Sécurité]

Part avion en retard = DIVIDE ( [Avion en retard], [Minutes de retard expliquées] )
```

## 4. Pages du rapport

| Page | Visuels |
|---|---|
| **1. Vue d'ensemble** | 4 cartes (Vols, Ponctualité, Taux d'annulation, Retard moyen), courbe du taux de retard par mois, barres par compagnie |
| **2. Aéroports et trajets** | Carte (taille = Vols, couleur = Taux de retard), top 10 des aéroports, tableau des trajets |
| **3. Causes** | Barres des 5 causes, causes par compagnie en barres empilées 100 %, annulations par motif |
| **4. Quand voyager ?** | Matrice jour × heure colorée selon le Taux de retard, barres par mois |

Pour les classements d'aéroports et de trajets, ajoutez un filtre sur `Vols` (par exemple au moins 1 000) :
sinon de très petits aéroports arrivent en tête par hasard.
