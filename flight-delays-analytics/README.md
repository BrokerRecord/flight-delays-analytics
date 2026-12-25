# Flight Delays Analytics : pourquoi les avions sont-ils en retard ?

**Projet personnel · SQL · dbt · PostgreSQL · Power BI**

Analyse des vols intérieurs américains de 2015 : ponctualité, causes des retards, aéroports et meilleurs moments pour voyager.

> Données historiques de 2015, publiées par le US Department of Transportation. Elles ne décrivent pas la situation actuelle.

## Architecture

```text
CSV Kaggle -> Python (COPY) -> PostgreSQL (raw) -> dbt (staging, intermediate, marts) -> Power BI
```

Schéma en étoile : `fct_flights` (une ligne par vol), `dim_date`, `dim_airline`, `dim_airport`.

## Lancer le projet

Prérequis : Docker Desktop, Python 3.10 à 3.13, Power BI Desktop. Commandes pour Windows PowerShell.

1. Téléchargez [les données sur Kaggle](https://www.kaggle.com/datasets/usdot/flight-delays) et placez `flights.csv`, `airlines.csv` et `airports.csv` dans `data/`.
2. Préparez Python :

   ```powershell
   python -m venv .venv
   .venv\Scripts\Activate.ps1
   pip install -r requirements.txt
   ```

3. Démarrez PostgreSQL et chargez les données :

   ```powershell
   docker compose up -d --wait
   python scripts/load_data.py
   ```

4. Construisez et testez les tables :

   ```powershell
   cd dbt
   dbt build --profiles-dir .
   ```

5. Ouvrez Power BI et suivez [`powerbi/mesures_dax.md`](powerbi/mesures_dax.md).

Pour essayer sans Kaggle : `python scripts/make_sample_data.py`, puis `python scripts/load_data.py --data-dir data/sample`. Ces données sont fictives.

## Problèmes de données traités

| Problème | Solution |
|---|---|
| En octobre, les aéroports sont codés par des nombres et non par leur code IATA | Code retrouvé grâce aux mêmes vols en septembre et en novembre (`int_airport_id_map`) |
| Les heures sont écrites `0545` | Conversion en minutes, puis en heure de départ |
| Les causes de retard sont souvent vides | Normal : elles ne sont renseignées qu'à partir de 15 minutes de retard à l'arrivée |
| Les vols annulés ou déroutés n'ont pas de retard à l'arrivée | Exclus du taux de retard, comptés à part |

## Définition

Un vol est **en retard** s'il arrive au moins **15 minutes** après l'heure prévue.

## Résultats

À compléter avec vos chiffres, une fois le tableau de bord terminé.
