"""Charge les 3 fichiers CSV de Kaggle dans PostgreSQL (schéma raw).

Usage : python scripts/load_data.py [--data-dir data]
Tout est chargé en texte : dbt s'occupe ensuite des types et du nettoyage.
"""
import argparse
import csv
import os
import sys
import time
from pathlib import Path

import psycopg
from psycopg import sql

TABLES = {
    "flights": [
        "year", "month", "day", "day_of_week", "airline", "flight_number", "tail_number",
        "origin_airport", "destination_airport", "scheduled_departure", "departure_time",
        "departure_delay", "taxi_out", "wheels_off", "scheduled_time", "elapsed_time",
        "air_time", "distance", "wheels_on", "taxi_in", "scheduled_arrival", "arrival_time",
        "arrival_delay", "diverted", "cancelled", "cancellation_reason", "air_system_delay",
        "security_delay", "airline_delay", "late_aircraft_delay", "weather_delay",
    ],
    "airlines": ["iata_code", "airline"],
    "airports": ["iata_code", "airport", "city", "state", "country", "latitude", "longitude"],
}


def check_file(path: Path, expected: list[str]) -> None:
    if not path.exists():
        sys.exit(f"Fichier introuvable : {path}\nPlacez les 3 CSV de Kaggle dans ce dossier.")
    with path.open(encoding="utf-8-sig", newline="") as f:
        header = [c.strip().lower() for c in next(csv.reader(f))]
    if header != expected:
        sys.exit(f"Colonnes inattendues dans {path.name} :\n{header}\nAttendu :\n{expected}")


def load(cur: psycopg.Cursor, name: str, path: Path) -> int:
    table = sql.Identifier("raw", name)
    columns = TABLES[name]
    # CREATE + TRUNCATE (et non DROP) : les modèles dbt dépendent de ces tables.
    cur.execute(sql.SQL(
        "CREATE TABLE IF NOT EXISTS {} (row_id bigint GENERATED ALWAYS AS IDENTITY, {})"
    ).format(table, sql.SQL(", ").join(sql.SQL("{} text").format(sql.Identifier(c)) for c in columns)))
    cur.execute(sql.SQL("TRUNCATE {} RESTART IDENTITY").format(table))
    copy_sql = sql.SQL("COPY {} ({}) FROM STDIN WITH (FORMAT csv, HEADER true)").format(
        table, sql.SQL(", ").join(map(sql.Identifier, columns)))
    with path.open("rb") as f, cur.copy(copy_sql) as copy:
        while chunk := f.read(1024 * 1024):
            copy.write(chunk)
    return cur.rowcount


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--data-dir", type=Path, default=Path("data"))
    data_dir = parser.parse_args().data_dir

    for name, columns in TABLES.items():
        check_file(data_dir / f"{name}.csv", columns)

    start = time.time()
    # Une seule transaction : si un fichier échoue, rien n'est modifié.
    with psycopg.connect(
        host=os.getenv("PG_HOST", "localhost"),
        port=os.getenv("PG_PORT", "5434"),
        user=os.getenv("PG_USER", "flights"),
        password=os.getenv("PG_PASSWORD", "flights"),
        dbname=os.getenv("PG_DATABASE", "flights"),
    ) as conn, conn.cursor() as cur:
        cur.execute("CREATE SCHEMA IF NOT EXISTS raw")
        for name in TABLES:
            print(f"raw.{name:<9}: {load(cur, name, data_dir / f'{name}.csv'):>10,} lignes")
    print(f"Terminé en {time.time() - start:.0f} s")


if __name__ == "__main__":
    main()
