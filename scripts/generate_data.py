"""Erzeugt synthetische Daten für eine fiktive Outdoor-App (Subscription-Funnel).

Alle Daten sind frei erfunden. Es werden CSV-Dateien in ../seeds geschrieben,
die dbt als Seeds lädt (Bronze-Schicht).

Aufruf:  python scripts/generate_data.py
"""
import csv
import random
from datetime import datetime, timedelta
from pathlib import Path

SEED = 42
N_USERS = 3000
START = datetime(2024, 1, 1)
END = datetime(2025, 12, 31)

SEEDS_DIR = Path(__file__).resolve().parent.parent / "seeds"

COUNTRIES = [
    (1, "DE", "Deutschland"),
    (2, "AT", "Österreich"),
    (3, "CH", "Schweiz"),
    (4, "FR", "Frankreich"),
    (5, "IT", "Italien"),
    (6, "NL", "Niederlande"),
]
PLATFORMS = [(1, "iOS"), (2, "Android"), (3, "Web")]
PLANS = [(1, "Free", 0.00), (2, "Pro", 29.99), (3, "Pro+", 59.99)]
FUNNEL = [
    (1, "visit", "Anonymer Besuch"),
    (2, "register", "Kostenloses Konto erstellt"),
    (3, "activation", "Erste Tour geplant oder gespeichert"),
    (4, "trial", "Testabo gestartet"),
    (5, "paid", "Bezahltes Abo"),
    (6, "renewal", "Abo verlängert"),
]
# Wahrscheinlichkeit, von einer Stufe zur nächsten zu kommen (frei erfunden)
STEP_PROB = {2: 0.35, 3: 0.60, 4: 0.18, 5: 0.45, 6: 0.60}
# Median-Tage bis zur nächsten Stufe (frei erfunden)
STEP_DAYS = {2: 0, 3: 3, 4: 10, 5: 14, 6: 365}


def random_start_date(rng: random.Random) -> datetime:
    """Saisonalität: im Sommer (Jun-Aug) mehr Besucher als im Winter."""
    span = (END - START).days - 400  # Platz für spätere Stufen
    while True:
        d = START + timedelta(days=rng.randint(0, span))
        weight = {6: 1.0, 7: 1.0, 8: 0.9, 5: 0.7, 9: 0.7}.get(d.month, 0.4)
        if rng.random() < weight:
            return d + timedelta(seconds=rng.randint(0, 86399))


def main() -> None:
    rng = random.Random(SEED)
    SEEDS_DIR.mkdir(parents=True, exist_ok=True)

    users, events = [], []
    event_id = 1
    for user_id in range(1, N_USERS + 1):
        country_id = rng.choices([c[0] for c in COUNTRIES], weights=[50, 15, 10, 10, 10, 5])[0]
        platform_id = rng.choices([p[0] for p in PLATFORMS], weights=[30, 35, 35])[0]
        ts = random_start_date(rng)
        users.append((user_id, f"user_{user_id:05d}", country_id, platform_id))

        reached_plan = 1
        for funnel_id in range(1, 7):
            if funnel_id > 1:
                if rng.random() > STEP_PROB[funnel_id]:
                    break
                days = max(0, int(rng.gauss(STEP_DAYS[funnel_id], STEP_DAYS[funnel_id] * 0.3 + 0.5)))
                ts = ts + timedelta(days=days, seconds=rng.randint(60, 7200))
            if ts > END:
                break
            if funnel_id >= 4:
                reached_plan = 2 if (funnel_id == 4 or rng.random() < 0.75) else 3
            events.append((event_id, user_id, funnel_id, reached_plan, platform_id,
                           ts.strftime("%Y-%m-%d %H:%M:%S")))
            event_id += 1

    def write(name, header, rows):
        with open(SEEDS_DIR / name, "w", newline="", encoding="utf-8") as f:
            w = csv.writer(f)
            w.writerow(header)
            w.writerows(rows)

    write("raw_users.csv", ["user_id", "user_name", "country_id", "platform_id"], users)
    write("raw_events.csv",
          ["event_id", "user_id", "funnel_id", "plan_id", "platform_id", "event_timestamp"], events)
    write("raw_countries.csv", ["country_id", "country_code", "country_name"], COUNTRIES)
    write("raw_platforms.csv", ["platform_id", "platform_name"], PLATFORMS)
    write("raw_plans.csv", ["plan_id", "plan_name", "price_eur"], PLANS)
    write("raw_funnel_stages.csv", ["funnel_id", "stage_name", "description"], FUNNEL)
    print(f"{len(users)} Nutzer, {len(events)} Events geschrieben nach {SEEDS_DIR}")


if __name__ == "__main__":
    main()
