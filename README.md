
# International Racing Championship

Command-line companion app and documentation for the International Racing Championship mini-world project.

## Project Overview

- **Database scripts:** `schema.sql` and `populate.sql` build and seed the MySQL schema described in the Phase 3 design.
- **CLI app:** `main_app.py` now exposes sixteen interactive commands (10 reads + 6 writes) implemented with raw SQL through PyMySQL and prints MySQL-style ASCII tables for every report so you can read the data at a glance.
- **Requirements:** Python 3.10+, MySQL 8+, and the `PyMySQL` package.

## Quick Start

1. **Create the database**
   ```sql
   SOURCE schema.sql;
   SOURCE populate.sql;
   ```
2. **Install Python dependencies**
   ```bash
   pip install -r requirements.txt
   ```
3. **Run the CLI**
   ```bash
   python main_app.py
   ```
4. **Connect** using your MySQL credentials when prompted (default host is `localhost`).


### Read / Analytical commands (1–10)

1. **View race calendar** – Lists every race with date, laps, and track location.
2. **Show team fleet** – Prompts for a team keyword and lists all associated cars with series details.
3. **Race results with points** – Prompts for race ID/name and shows classified results plus position points.
4. **Sponsor spend summary** – Aggregates race-deal counts and total spend per sponsor (top 20).
5. **Maintenance history for a car** – Prompts for car registration/name and prints its maintenance log with costs.
6. **Driver points leaderboard** – Sums points across all races and displays the top N performers.
7. **Track utilization report** – Shows how many races (and laps) have been hosted at each track.
8. **Strategy board for a race** – Lists every recorded strategy for the selected race.
9. **Official assignments lookup** – Search by official or race name to see steward assignments.
10. **Car sponsorship roster** – Displays the sponsor list for a specific car.

### Write commands (11–16)

11. **Add maintenance record (INSERT)** – Adds a new maintenance entry after validating the car and service type.
12. **Add pit crew member (INSERT)** – Inserts a new crew member for a team with role + efficiency rating.
13. **Update car team assignment (UPDATE)** – Reassigns a car to a different team (or leaves it unassigned).
14. **Update sponsor race deal (UPDATE)** – Adjusts the cost/exposure for a sponsor’s race activation.
15. **Remove car sponsor (DELETE)** – Deletes a link between a car and a sponsor brand.
16. **Delete maintenance record (DELETE)** – Removes a maintenance record by car+date+service type.

> Tip: Run option 1 first during demos to remind yourself of race IDs and team names.

## Practice Run & Demo Flow (≤5 minutes)

The safest way to rehearse (and later film) is to reset the database, run all 16 commands, then reset again. Writes are permanent, but resetting is as easy as re-running the two SQL scripts.

1. **Reset / seed the DB** (any time you want a clean slate):
   ```sql
   SOURCE schema.sql;
   SOURCE populate.sql;
   ```
2. **Open two terminals:**
   - *Terminal A (DB view):*
     ```bash
     mysql -u <user> -p international_racing_championship
     ```
   - *Terminal B (CLI):*
     ```bash
     python main_app.py
     ```
3. **Run reads (options 1–10):** Trigger each command once, narrating what the output demonstrates. Option 6 prompts for how many drivers to list; options 8 and 9 ask for race/official keywords.
4. **Run writes (options 11–16):** For each write, follow the same mini-script:
   1. **Before:** In Terminal A, run the paired `SELECT ...` (see table below) to show current state.
   2. **Action:** In Terminal B, execute the CLI option and provide inputs.
   3. **After:** Re-run the exact same `SELECT` in Terminal A to prove the change.
5. **Quit:** Enter `q` in the CLI and `exit` in MySQL.
6. **Need to rehearse again?** Re-run the two `SOURCE` commands to rebuild + repopulate the DB.

### Suggested "before/after" SQL for the six write commands

| CLI Option | Purpose | Example SELECT for proof |
| --- | --- | --- |
| 11 – Add maintenance record | Shows new row appended | `SELECT * FROM Maintenance_Record WHERE car_id = 1 ORDER BY service_date DESC;` |
| 12 – Add pit crew member | Shows crew roster growth | `SELECT * FROM Pit_Crew_Member WHERE team_id = 1 ORDER BY member_name;` |
| 13 – Update car team assignment | Shows new team_id | `SELECT registration_number, team_id FROM Car WHERE registration_number = '95-LIGHT';` |
| 14 – Update sponsor race deal | Shows new cost/exposure | `SELECT * FROM Sponsor_Race_Deal WHERE sponsor_id = 2 AND race_id = 1;` |
| 15 – Remove car sponsor | Confirms row removal | `SELECT * FROM Car_Sponsor WHERE car_id = 1;` |
| 16 – Delete maintenance record | Confirms row deletion | `SELECT * FROM Maintenance_Record WHERE car_id = 1;` |

> Tip: Run option 1 first during demos to remind yourself of race IDs, track IDs, and team spellings before the interactive prompts.

### Example SQL snippets for the "before/after" shots

```sql
-- Maintenance audit for option 6
SELECT * FROM Maintenance_Record WHERE car_id = 1 ORDER BY service_date DESC;

-- Team assignment for option 7
SELECT car_id, registration_number, team_id FROM Car WHERE registration_number = '95-LIGHT';

-- Sponsors for option 8
SELECT * FROM Car_Sponsor WHERE car_id = 1;
```

## Troubleshooting & Reset Tips

- **I messed up my data during practice.** Just rerun `SOURCE schema.sql;` followed by `SOURCE populate.sql;` to recreate the entire DB in seconds.
- **Authentication errors.** Confirm MySQL is running and that the username/password matches a user with access to `international_racing_championship`.
- **Foreign-key failures during inserts.** Ensure the referenced `Car`, `Service_Type`, or `Team` exists (options 1, 2, 5, and 10 help you confirm IDs).
- **Duplicate composite keys for maintenance.** Use a different `service_date` or `service_type` combination for the same car, or delete the old record first via option 16.

