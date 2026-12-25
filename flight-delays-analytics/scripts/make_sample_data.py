"""Crée un petit jeu de données FICTIF, au même format que Kaggle, pour tester le projet.

Usage : python scripts/make_sample_data.py   (écrit dans data/sample)
Ne publiez jamais de résultats calculés sur ces données.
"""
import csv
import math
import random
from datetime import date, timedelta
from pathlib import Path

from load_data import TABLES

random.seed(42)
AIRPORTS = [
    ("ATL", "Atlanta", "GA", 33.64, -84.43), ("ORD", "Chicago", "IL", 41.98, -87.90),
    ("DFW", "Dallas-Fort Worth", "TX", 32.90, -97.04), ("LAX", "Los Angeles", "CA", 33.94, -118.41),
    ("JFK", "New York", "NY", 40.64, -73.78), ("SFO", "San Francisco", "CA", 37.62, -122.37),
    ("SEA", "Seattle", "WA", 47.45, -122.31), ("ECP", "Panama City", "FL", None, None),
]
IDS = {a[0]: str(10001 + 137 * i) for i, a in enumerate(AIRPORTS)}
AIRLINES = [("AA", "American Airlines Inc."), ("DL", "Delta Air Lines Inc."), ("UA", "United Air Lines Inc.")]


def distance(a, b):
    lat1, lon1, lat2, lon2 = [math.radians(v) for v in (a[3] or 30.3, a[4] or -85.8, b[3] or 30.3, b[4] or -85.8)]
    h = math.sin((lat2 - lat1) / 2) ** 2 + math.cos(lat1) * math.cos(lat2) * math.sin((lon2 - lon1) / 2) ** 2
    return round(2 * 3959 * math.asin(math.sqrt(h)))


def shift(hhmm, minutes):
    t = (hhmm // 100 * 60 + hhmm % 100 + minutes) % 1440
    return "2400" if t == 0 else f"{t // 60:02d}{t % 60:02d}"


def main():
    out = Path("data/sample")
    out.mkdir(parents=True, exist_ok=True)
    pairs = [(a, b) for a in AIRPORTS for b in AIRPORTS if a != b]
    routes = [(random.choice(AIRLINES)[0], 100 + i, a, b, random.randint(5, 22) * 100 + random.choice([0, 15, 30, 45]))
              for i, (a, b) in enumerate(pairs * 2)]
    with (out / "flights.csv").open("w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow([c.upper() for c in TABLES["flights"]])
        for n in range(365):
            d = date(2015, 1, 1) + timedelta(days=n)
            for airline, num, a, b, dep in routes:
                code = (lambda x: IDS[x[0]]) if d.month == 10 else (lambda x: x[0])
                dist = distance(a, b)
                sched = round(dist / 7.5) + 35
                cancelled = random.random() < 0.015
                diverted = not cancelled and random.random() < 0.003
                delay = round(random.gauss(-4, 9) + (random.expovariate(1 / 45) if random.random() < 0.22 else 0))
                causes = [""] * 5
                if not cancelled and not diverted and delay >= 15:
                    causes = ["0"] * 5
                    causes[random.choices(range(5), [23, 1, 32, 39, 5])[0]] = str(delay)
                flown = not cancelled and not diverted
                w.writerow([
                    d.year, d.month, d.day, d.isoweekday(), airline, num, "N" + str(num),
                    code(a), code(b), f"{dep:04d}", "" if cancelled else shift(dep, delay),
                    "" if cancelled else delay, "" if cancelled else 15, "" if cancelled else shift(dep, delay + 15),
                    sched, sched if flown else "", sched - 22 if flown else "", dist,
                    shift(dep, delay + sched - 7) if flown else "", 7 if flown else "", shift(dep, sched),
                    shift(dep, sched + delay) if flown else "", delay if flown else "",
                    int(diverted), int(cancelled), random.choice("ABC") if cancelled else "", *causes])
    with (out / "airlines.csv").open("w", newline="", encoding="utf-8") as f:
        csv.writer(f).writerows([("IATA_CODE", "AIRLINE"), *AIRLINES])
    with (out / "airports.csv").open("w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow([c.upper() for c in TABLES["airports"]])
        w.writerows((c, f"{city} Airport", city, st, "USA", lat, lon) for c, city, st, lat, lon in AIRPORTS)
    print(f"Données fictives écrites dans {out}")


if __name__ == "__main__":
    main()
