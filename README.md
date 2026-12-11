# outdoor-subscription-funnel-dbt
dbt-Projekt mit Medallion-Architektur (Bronze/Silver/Gold), Sternschema, inkrementellem Laden, Tests und CI/CD (GitHub Actions) auf synthetischen Daten einer fiktiven Outdoor-App.


Beispielprojekt: Analytics Engineering für den Subscription-Funnel einer **fiktiven** Outdoor-App
(Visit → Register → Activation → Trial → Paid → Renewal).
Alle Daten sind **synthetisch** und frei erfunden. Es besteht kein Bezug zu einem realen Unternehmen.

*English summary: dbt project (DuckDB) that models a synthetic freemium-subscription funnel with a
medallion layout (seeds → staging → marts), a star schema, an incremental fact table, automated tests and CI.*

## Architektur (Medaillon)

![Überblick](docs/architecture.png) 

## Datenmodell (Sternschema)

![Datenmodell](docs/data-model.png)


| Schicht | Inhalt |
|---|---|
| Bronze | Synthetische Rohdaten als dbt-Seeds (`seeds/`), erzeugt mit `scripts/generate_data.py` |
| Silver | Typisierung und Bereinigung (`models/staging/`) |
| Gold | Sternschema: `fct_funnel_events` mit `dim_user`, `dim_date`, `dim_plan`, `dim_platform`, `dim_country`, `dim_funnel` sowie KPI-Modelle (`kpi_*`) |

**Sternschema:** Jede Dimension steht zur Faktentabelle in einer Beziehung *eins zu viele* mit einer Filterrichtung.

## Was das Projekt zeigt

- **Datenmodellierung:** Medallion-Schichten, Sternschema, Datumsdimension mit Jahreszeit
- **Inkrementelles Laden:** `fct_funnel_events` lädt nur neue Events (`is_incremental()`)
- **Tests:** Standardtests (unique, not_null, relationships, accepted_values) und ein eigener Test für die Reihenfolge der Funnel-Stufen (`tests/assert_funnel_order.sql`)
- **Data Catalogue:** `dbt docs generate && dbt docs serve` erzeugt Dokumentation und Lineage
- **CI/CD:** Lint, Build, Tests und automatisch veröffentlichte Dokumentation mit GitHub Actions (siehe unten)

## CI/CD

| Baustein | Was passiert |
|---|---|
| **Pull Request / Push** (`.github/workflows/dbt.yml`) | 1. SQL-Lint mit sqlfluff. 2. `dbt build` (Seeds, Modelle, alle Tests). 3. Zweitlauf des inkrementellen Faktenmodells, um zu prüfen, dass es wiederholbar ist. |
| **Merge auf main** (`.github/workflows/docs.yml`) | Baut die "Produktion" (`--target prod`) und veröffentlicht die dbt-Dokumentation (Data Catalogue, Lineage) auf GitHub Pages. |
| **Umgebungen** (`profiles.yml`) | `dev` und `prod` mit getrennten Datenbankdateien. Entwickelt wird in `dev`, nach dem Merge entsteht `prod`. |
| **Datenvertrag** (`models/schema.yml`) | `fct_funnel_events` hat einen dbt-Contract: Spaltennamen und Datentypen sind verbindlich. Ändert sich das Schema, schlägt der Lauf fehl (`on_schema_change='fail'`), statt still falsche Daten zu liefern. |

Einmalig einzurichten: im GitHub-Repo unter *Settings → Pages* als Quelle "GitHub Actions" wählen.

## KPIs

- `kpi_funnel_conversion`: Nutzer pro Stufe, Konversion zur Vorstufe und zum Besuch, Abbruch vor der nächsten Stufe
- `kpi_time_to_activation`: Median der Tage von Registrierung bis zur ersten Tour, pro Plattform

## Dashboard (Power BI)

![Funnel](docs/dashboard-funnel.png)

![Saisonalität](docs/dashboard-saisonalitaet.png)

![Geografie](docs/dashboard-geografie.png)

## Lokal ausführen

```bash
pip install -r requirements.txt
python scripts/generate_data.py        # optional, die Seeds liegen bereits im Repo
dbt build --profiles-dir .
dbt docs generate --profiles-dir . && dbt docs serve --profiles-dir .
```

Die Ergebnisse liegen in der Datei `outdoor_funnel_dev.duckdb` (für `--target prod`: `outdoor_funnel_prod.duckdb`).
SQL-Lint: `sqlfluff lint models tests`

## Annahmen

- Ein Tracking-Event pro Funnel-Stufe ist vorhanden.
- Nutzer sind geräteübergreifend über dieselbe `user_id` identifizierbar.
- Preise (Pro 29,99 €, Pro+ 59,99 €) sind frei gewählte Beispielwerte.

## Mögliche Erweiterungen

- Umstellung auf den Fabric-Adapter (`dbt-fabric`). Dafür `dim_date` auf T-SQL anpassen.
- Weitere Modelle: MRR, ARPU, Churn
- Power-BI-Bericht auf Basis der Gold-Tabellen

## Lizenz

Nach Wahl, z. B. MIT.

