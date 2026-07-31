"""Command-line interface for the International Racing Championship database.

Implements ten analytical (read) queries and six data-changing operations
(two INSERT, two UPDATE, two DELETE) using raw SQL. All statements are
parameterized to avoid SQL injection and align with the Phase 4 project
requirements.
"""

from __future__ import annotations

import sys
from datetime import datetime
from getpass import getpass
from typing import Any, Callable, Dict, List, Optional, Sequence, Tuple, Union

import pymysql
from pymysql.cursors import DictCursor

DB_NAME = "international_racing_championship"
DEFAULT_HOST = "localhost"


def get_db_connection(user: str, password: str, host: str, database: str) -> Optional[pymysql.connections.Connection]:
    """Create a new MySQL connection using PyMySQL."""

    try:
        connection = pymysql.connect(
            host=host,
            user=user,
            password=password,
            database=database,
            cursorclass=DictCursor,
            autocommit=False,
        )
        print("✅ Connected to MySQL.")
        return connection
    except pymysql.Error as exc:
        print(f"❌ Unable to connect to MySQL: {exc}", file=sys.stderr)
        return None


def prompt_non_empty(prompt_text: str) -> str:
    """Prompt until the user provides non-empty text."""

    while True:
        value = input(prompt_text).strip()
        if value:
            return value
        print("Input cannot be empty. Please try again.")


def parse_date_input(prompt_text: str) -> str:
    """Prompt for a YYYY-MM-DD date string and validate it."""

    while True:
        candidate = input(prompt_text).strip()
        try:
            datetime.strptime(candidate, "%Y-%m-%d")
            return candidate
        except ValueError:
            print("Please enter a valid date in YYYY-MM-DD format.")


def parse_decimal_input(prompt_text: str, allow_blank: bool = False, default: Optional[float] = None) -> Optional[float]:
    """Prompt for a numeric (float) value, optionally allowing blank responses."""

    while True:
        raw = input(prompt_text).strip()
        if not raw:
            if allow_blank:
                return default
            print("Input cannot be blank.")
            continue
        try:
            return float(raw)
        except ValueError:
            print("Please enter a numeric value (e.g., 1234.56).")


def parse_int_with_default(prompt_text: str, default: int, minimum: int = 1, maximum: Optional[int] = None) -> int:
    """Prompt for an integer, returning the default if blank and enforcing bounds."""

    while True:
        raw = input(prompt_text).strip()
        if not raw:
            return default
        try:
            value = int(raw)
        except ValueError:
            print("Please enter a whole number.")
            continue
        if value < minimum:
            print(f"Value must be at least {minimum}.")
            continue
        if maximum is not None and value > maximum:
            print(f"Value must be at most {maximum}.")
            continue
        return value


ColumnAccessor = Union[str, Callable[[Dict[str, Any]], Any]]
ColumnSpec = Tuple[str, ColumnAccessor]


def format_table(rows: Sequence[Dict[str, Any]], columns: Sequence[ColumnSpec]) -> str:
    """Return a MySQL-style ASCII table for the provided rows and column specs."""

    if not rows:
        return "(no rows)"

    def resolve(row: Dict[str, Any], accessor: ColumnAccessor) -> str:
        value = accessor(row) if callable(accessor) else row.get(accessor, "")
        return "" if value is None else str(value)

    widths: List[int] = [len(header) for header, _ in columns]
    rendered_rows: List[List[str]] = []

    for row in rows:
        current: List[str] = []
        for idx, (_, accessor) in enumerate(columns):
            cell = resolve(row, accessor)
            widths[idx] = max(widths[idx], len(cell))
            current.append(cell)
        rendered_rows.append(current)

    border = "+" + "+".join("-" * (width + 2) for width in widths) + "+"
    header = "|" + "|".join(
        f" {columns[idx][0].ljust(widths[idx])} "
        for idx in range(len(columns))
    ) + "|"

    lines = [border, header, border]
    for row in rendered_rows:
        line = "|" + "|".join(
            f" {row[idx].ljust(widths[idx])} "
            for idx in range(len(columns))
        ) + "|"
        lines.append(line)
    lines.append(border)
    lines.append(f"{len(rendered_rows)} row(s)")
    return "\n".join(lines)


def list_race_calendar(connection: pymysql.connections.Connection) -> None:
    """List all scheduled races together with their track details."""

    sql = """
        SELECT r.race_id, r.event_name, r.date, r.laps,
               t.track_name, t.location
        FROM Race r
        JOIN Track t ON r.track_id = t.track_id
        ORDER BY r.date ASC;
    """
    with connection.cursor() as cursor:
        cursor.execute(sql)
        rows = cursor.fetchall()

    if not rows:
        print("No races found.")
        return

    print("\n--- Race Calendar ---")
    columns: Sequence[ColumnSpec] = [
        ("Race ID", "race_id"),
        ("Event", "event_name"),
        ("Date", "date"),
        ("Laps", "laps"),
        ("Track", "track_name"),
        ("Location", "location"),
    ]
    print(format_table(rows, columns))


def show_team_fleet(connection: pymysql.connections.Connection) -> None:
    """Display all cars for a team keyword, along with series info."""

    keyword = prompt_non_empty("Team name or keyword: ")
    like_pattern = f"%{keyword}%"
    sql = """
        SELECT t.team_name, c.registration_number, c.name, c.car_type,
               COALESCE(
                   CONCAT('Piston Cup points: ', pcr.piston_cup_points),
                   CONCAT('Grand Prix aero: ', gpr.aerodynamic_package)
               ) AS series_details
        FROM Team t
        JOIN Car c ON c.team_id = t.team_id
        LEFT JOIN Piston_Cup_Racer pcr ON pcr.car_id = c.car_id
        LEFT JOIN Grand_Prix_Racer gpr ON gpr.car_id = c.car_id
        WHERE t.team_name LIKE %s
        ORDER BY t.team_name, c.name;
    """
    with connection.cursor() as cursor:
        cursor.execute(sql, (like_pattern,))
        rows = cursor.fetchall()

    if not rows:
        print("No cars match that team keyword. Try option 1 to view the full list of teams/races.")
        return

    print("\n--- Team Fleet ---")
    columns: Sequence[ColumnSpec] = [
        ("Team", "team_name"),
        ("Registration", "registration_number"),
        ("Car", "name"),
        ("Type", "car_type"),
        ("Series Detail", lambda r: r["series_details"] or "N/A"),
    ]
    print(format_table(rows, columns))


def _resolve_race_id(connection: pymysql.connections.Connection, identifier: str) -> Optional[Tuple[int, str]]:
    """Return (race_id, event_name) for an identifier (ID or partial name)."""

    query_by_id = identifier.isdigit()
    sql_id = "SELECT race_id, event_name FROM Race WHERE race_id = %s"
    sql_name = "SELECT race_id, event_name FROM Race WHERE event_name LIKE %s ORDER BY date DESC LIMIT 1"

    with connection.cursor() as cursor:
        if query_by_id:
            cursor.execute(sql_id, (int(identifier),))
        else:
            cursor.execute(sql_name, (f"%{identifier}%",))
        row = cursor.fetchone()
    return (row["race_id"], row["event_name"]) if row else None


def race_results_with_points(connection: pymysql.connections.Connection) -> None:
    """Show classified results for a race, including series points."""

    identifier = prompt_non_empty("Race ID or part of race name: ")
    resolved = _resolve_race_id(connection, identifier)
    if not resolved:
        print("Race not found. Use option 1 to view IDs.")
        return

    race_id, event_name = resolved
    sql = """
        SELECT pi.final_position,
               c.registration_number,
               c.name,
               ppm.points_earned
        FROM Participates_In pi
        JOIN Car c ON c.car_id = pi.car_id
        JOIN Position_Points_Mapping ppm ON ppm.final_position = pi.final_position
        WHERE pi.race_id = %s
        ORDER BY pi.final_position ASC;
    """
    with connection.cursor() as cursor:
        cursor.execute(sql, (race_id,))
        rows = cursor.fetchall()

    if not rows:
        print("No classification data for that race yet.")
        return

    print(f"\n--- {event_name} Results ---")
    columns: Sequence[ColumnSpec] = [
        ("Pos", "final_position"),
        ("Registration", "registration_number"),
        ("Driver", "name"),
        ("Points", "points_earned"),
    ]
    print(format_table(rows, columns))


def sponsor_spend_summary(connection: pymysql.connections.Connection) -> None:
    """Aggregate sponsor race deals by total spend."""

    sql = """
        SELECT s.brand_name,
               COUNT(srd.race_id) AS deals,
               IFNULL(SUM(srd.cost), 0) AS total_cost
        FROM Sponsor s
        LEFT JOIN Sponsor_Race_Deal srd ON s.sponsor_id = srd.sponsor_id
        GROUP BY s.sponsor_id, s.brand_name
        ORDER BY total_cost DESC, s.brand_name ASC
        LIMIT 20;
    """
    with connection.cursor() as cursor:
        cursor.execute(sql)
        rows = cursor.fetchall()

    if not rows:
        print("No sponsor information is available.")
        return

    print("\n--- Top Sponsor Investments ---")
    columns: Sequence[ColumnSpec] = [
        ("Sponsor", "brand_name"),
        ("Deals", "deals"),
        ("Total Spend", lambda r: f"${r['total_cost']:,.2f}"),
    ]
    print(format_table(rows, columns))


def top_drivers_leaderboard(connection: pymysql.connections.Connection) -> None:
    """Show the highest scoring drivers across all races."""

    limit_value = parse_int_with_default("How many drivers should be listed? [10]: ", default=10, minimum=1, maximum=50)
    sql = """
        SELECT c.registration_number,
               c.name,
               t.team_name,
               SUM(ppm.points_earned) AS total_points,
               COUNT(*) AS races_entered
        FROM Participates_In pi
        JOIN Car c ON c.car_id = pi.car_id
        JOIN Position_Points_Mapping ppm ON ppm.final_position = pi.final_position
        LEFT JOIN Team t ON t.team_id = c.team_id
        GROUP BY c.car_id, c.registration_number, c.name, t.team_name
        ORDER BY total_points DESC, races_entered DESC, c.name ASC
        LIMIT %s;
    """
    with connection.cursor() as cursor:
        cursor.execute(sql, (limit_value,))
        rows = cursor.fetchall()

    if not rows:
        print("No participation data is available yet.")
        return

    print("\n--- Driver Points Leaderboard ---")
    ranked_rows = [{**row, "_rank": f"#{idx}"} for idx, row in enumerate(rows, start=1)]
    columns: Sequence[ColumnSpec] = [
        ("Rank", "_rank"),
        ("Driver", "name"),
        ("Registration", "registration_number"),
        ("Team", lambda r: r["team_name"] or "Independent"),
        ("Races", "races_entered"),
        ("Points", "total_points"),
    ]
    print(format_table(ranked_rows, columns))


def track_utilization_report(connection: pymysql.connections.Connection) -> None:
    """Summarize how frequently each track is used."""

    sql = """
        SELECT t.track_name,
               t.location,
               COUNT(r.race_id) AS races_hosted,
               IFNULL(SUM(r.laps), 0) AS total_laps
        FROM Track t
        LEFT JOIN Race r ON r.track_id = t.track_id
        GROUP BY t.track_id, t.track_name, t.location
        ORDER BY races_hosted DESC, t.track_name ASC;
    """
    with connection.cursor() as cursor:
        cursor.execute(sql)
        rows = cursor.fetchall()

    if not rows:
        print("No track data available.")
        return

    print("\n--- Track Utilization ---")
    columns: Sequence[ColumnSpec] = [
        ("Track", "track_name"),
        ("Location", "location"),
        ("Races", "races_hosted"),
        ("Total Laps", "total_laps"),
    ]
    print(format_table(rows, columns))


def strategy_board_for_race(connection: pymysql.connections.Connection) -> None:
    """Display all submitted strategies for a race."""

    identifier = prompt_non_empty("Race ID or part of race name: ")
    resolved = _resolve_race_id(connection, identifier)
    if not resolved:
        print("Race not found. Try option 1 to see the calendar.")
        return

    race_id, event_name = resolved
    sql = """
        SELECT tm.team_name,
               st.pit_stop_plan,
               st.target_lap_time,
               st.fuel_load,
               tr.track_name
        FROM Strategy st
        JOIN Team tm ON tm.team_id = st.team_id
        JOIN Track tr ON tr.track_id = st.track_id
        WHERE st.race_id = %s
        ORDER BY tm.team_name;
    """
    with connection.cursor() as cursor:
        cursor.execute(sql, (race_id,))
        rows = cursor.fetchall()

    if not rows:
        print("No strategies have been logged for this race yet.")
        return

    print(f"\n--- Strategy Board: {event_name} ---")
    columns: Sequence[ColumnSpec] = [
        ("Team", "team_name"),
        ("Plan", "pit_stop_plan"),
        ("Target Lap (s)", "target_lap_time"),
        ("Fuel (kg)", "fuel_load"),
        ("Track", "track_name"),
    ]
    print(format_table(rows, columns))


def official_assignments_lookup(connection: pymysql.connections.Connection) -> None:
    """Search which officials are assigned to which races."""

    mode = input("Search by (o)fficial or (r)ace? [o]: ").strip().lower() or "o"
    if mode not in {"o", "r"}:
        print("Invalid selection. Please choose 'o' or 'r'.")
        return

    keyword = prompt_non_empty("Enter a name keyword: ")
    if mode == "o":
        sql = """
            SELECT o.name AS official_name,
                   r.event_name,
                   r.date
            FROM Official_Race orr
            JOIN Official o ON o.official_id = orr.official_id
            JOIN Race r ON r.race_id = orr.race_id
            WHERE o.name LIKE %s
            ORDER BY r.date ASC;
        """
    else:
        sql = """
            SELECT o.name AS official_name,
                   r.event_name,
                   r.date
            FROM Official_Race orr
            JOIN Official o ON o.official_id = orr.official_id
            JOIN Race r ON r.race_id = orr.race_id
            WHERE r.event_name LIKE %s
            ORDER BY o.name ASC;
        """

    with connection.cursor() as cursor:
        cursor.execute(sql, (f"%{keyword}%",))
        rows = cursor.fetchall()

    if not rows:
        print("No assignments match that keyword.")
        return

    print("\n--- Official Assignments ---")
    columns: Sequence[ColumnSpec] = [
        ("Official", "official_name"),
        ("Event", "event_name"),
        ("Date", "date"),
    ]
    print(format_table(rows, columns))


def car_sponsorship_roster(connection: pymysql.connections.Connection) -> None:
    """List all sponsors backing a particular car."""

    identifier = prompt_non_empty("Car registration (exact) or part of car name: ")
    sql = """
        SELECT c.registration_number,
               c.name,
               s.brand_name
        FROM Car_Sponsor cs
        JOIN Car c ON c.car_id = cs.car_id
        JOIN Sponsor s ON s.sponsor_id = cs.sponsor_id
        WHERE c.registration_number = %s OR c.name LIKE %s
        ORDER BY s.brand_name;
    """
    with connection.cursor() as cursor:
        cursor.execute(sql, (identifier, f"%{identifier}%"))
        rows = cursor.fetchall()

    if not rows:
        print("That car currently has no sponsors on record.")
        return

    print("\n--- Car Sponsors ---")
    columns: Sequence[ColumnSpec] = [
        ("Registration", "registration_number"),
        ("Car", "name"),
        ("Sponsor", "brand_name"),
    ]
    print(format_table(rows, columns))


def maintenance_history_for_car(connection: pymysql.connections.Connection) -> None:
    """List maintenance records for a specific car."""

    identifier = prompt_non_empty("Car registration (exact) or part of car name: ")
    sql = """
        SELECT c.registration_number, c.name, mr.service_date,
               mr.service_type, st.cost, mr.mechanic_name
        FROM Maintenance_Record mr
        JOIN Car c ON c.car_id = mr.car_id
        JOIN Service_Type st ON st.service_type = mr.service_type
        WHERE c.registration_number = %s OR c.name LIKE %s
        ORDER BY mr.service_date DESC;
    """
    with connection.cursor() as cursor:
        cursor.execute(sql, (identifier, f"%{identifier}%"))
        rows = cursor.fetchall()

    if not rows:
        print("No maintenance history found for that car.")
        return

    print("\n--- Maintenance History ---")
    columns: Sequence[ColumnSpec] = [
        ("Date", "service_date"),
        ("Registration", "registration_number"),
        ("Car", "name"),
        ("Service", "service_type"),
        ("Cost", lambda r: f"${r['cost']:,.2f}"),
        ("Mechanic", "mechanic_name"),
    ]
    print(format_table(rows, columns))


def add_maintenance_record(connection: pymysql.connections.Connection) -> None:
    """Insert a brand-new maintenance record (INSERT)."""

    registration = prompt_non_empty("Car registration number: ")
    service_date = parse_date_input("Service date (YYYY-MM-DD): ")
    service_type = prompt_non_empty("Service type (must exist in Service_Type): ")
    mechanic_name = prompt_non_empty("Mechanic name: ")

    lookup_car_sql = "SELECT car_id FROM Car WHERE registration_number = %s"
    lookup_service_sql = "SELECT service_type FROM Service_Type WHERE service_type = %s"
    insert_sql = """
        INSERT INTO Maintenance_Record (car_id, service_date, service_type, mechanic_name)
        VALUES (%s, %s, %s, %s);
    """

    with connection.cursor() as cursor:
        cursor.execute(lookup_car_sql, (registration,))
        car = cursor.fetchone()
        if not car:
            print("Unknown car registration.")
            return

        cursor.execute(lookup_service_sql, (service_type,))
        if not cursor.fetchone():
            print("Service type not recognized. Use one of the seeded Service_Type values.")
            return

        try:
            cursor.execute(insert_sql, (car["car_id"], service_date, service_type, mechanic_name))
            connection.commit()
            print("Maintenance record inserted successfully.")
        except pymysql.Error as exc:
            connection.rollback()
            print(f"Insert failed: {exc}")


def add_pit_crew_member(connection: pymysql.connections.Connection) -> None:
    """Insert a new pit-crew member for a team (INSERT)."""

    team_name = prompt_non_empty("Team name (exact as stored): ")
    member_name = prompt_non_empty("Crew member name: ")
    role = prompt_non_empty("Crew role: ")
    rating = parse_decimal_input("Efficiency rating (0-10, e.g., 8.75): ")
    if rating is None or not (0 <= rating <= 10):
        print("Efficiency rating must be between 0 and 10.")
        return

    lookup_team_sql = "SELECT team_id FROM Team WHERE team_name = %s"
    insert_sql = """
        INSERT INTO Pit_Crew_Member (team_id, member_name, role, efficiency_rating)
        VALUES (%s, %s, %s, %s);
    """

    with connection.cursor() as cursor:
        cursor.execute(lookup_team_sql, (team_name,))
        team = cursor.fetchone()
        if not team:
            print("Team not found. Use option 1 to review team names.")
            return

        try:
            cursor.execute(insert_sql, (team["team_id"], member_name, role, rating))
            connection.commit()
            print(f"Added {member_name} to {team_name} pit crew.")
        except pymysql.Error as exc:
            connection.rollback()
            print(f"Insert failed: {exc}")


def update_car_team_assignment(connection: pymysql.connections.Connection) -> None:
    """Update the team assignment for a car (UPDATE)."""

    registration = prompt_non_empty("Car registration number: ")
    new_team = input("New team name (leave blank to unassign): ").strip()

    lookup_car_sql = """
        SELECT c.car_id, c.team_id, t.team_name
        FROM Car c
        LEFT JOIN Team t ON t.team_id = c.team_id
        WHERE c.registration_number = %s;
    """
    lookup_team_sql = "SELECT team_id FROM Team WHERE team_name = %s"
    update_sql = "UPDATE Car SET team_id = %s WHERE car_id = %s"

    with connection.cursor() as cursor:
        cursor.execute(lookup_car_sql, (registration,))
        car = cursor.fetchone()
        if not car:
            print("Car not found.")
            return

        if new_team:
            cursor.execute(lookup_team_sql, (new_team,))
            team = cursor.fetchone()
            if not team:
                print("Team name not recognized. Use option 1 to view existing teams.")
                return
            target_team_id = team["team_id"]
        else:
            target_team_id = None

        try:
            cursor.execute(update_sql, (target_team_id, car["car_id"]))
            connection.commit()
            prev_team = car.get("team_name") or "Unassigned"
            new_team_label = new_team if new_team else "Unassigned"
            print(f"Team assignment updated: {prev_team} -> {new_team_label}.")
        except pymysql.Error as exc:
            connection.rollback()
            print(f"Update failed: {exc}")


def update_sponsor_race_deal(connection: pymysql.connections.Connection) -> None:
    """Update the commercial terms for a sponsor's race deal (UPDATE)."""

    sponsor_name = prompt_non_empty("Sponsor brand name: ")
    sponsor_lookup_sql = "SELECT sponsor_id FROM Sponsor WHERE brand_name = %s"
    identifier = prompt_non_empty("Race ID or part of race name: ")

    with connection.cursor() as cursor:
        cursor.execute(sponsor_lookup_sql, (sponsor_name,))
        sponsor = cursor.fetchone()
        if not sponsor:
            print("Sponsor not found.")
            return

    resolved = _resolve_race_id(connection, identifier)
    if not resolved:
        print("Race not found.")
        return

    race_id, event_name = resolved
    select_sql = """
        SELECT cost, exposure_time
        FROM Sponsor_Race_Deal
        WHERE sponsor_id = %s AND race_id = %s;
    """
    update_sql = """
        UPDATE Sponsor_Race_Deal
        SET cost = %s, exposure_time = %s
        WHERE sponsor_id = %s AND race_id = %s;
    """

    with connection.cursor() as cursor:
        cursor.execute(select_sql, (sponsor["sponsor_id"], race_id))
        current = cursor.fetchone()
        if not current:
            print("This sponsor does not have a deal for that race yet.")
            return

        new_cost = parse_decimal_input(
            f"New cost (current ${current['cost']:,.2f}): ", allow_blank=False
        )
        exposure_prompt = f"New exposure time in seconds (current {current['exposure_time']}): "
        new_exposure = parse_int_with_default(exposure_prompt, default=current["exposure_time"], minimum=1)

        try:
            cursor.execute(
                update_sql,
                (new_cost, new_exposure, sponsor["sponsor_id"], race_id),
            )
            connection.commit()
            print(
                f"Updated {sponsor_name}'s deal for {event_name}: "
                f"${current['cost']:,.2f} -> ${new_cost:,.2f}, exposure {current['exposure_time']} -> {new_exposure} sec"
            )
        except pymysql.Error as exc:
            connection.rollback()
            print(f"Update failed: {exc}")


def remove_car_sponsor_relationship(connection: pymysql.connections.Connection) -> None:
    """Delete the sponsor relationship for a car (DELETE)."""

    registration = prompt_non_empty("Car registration number: ")
    sponsor_name = prompt_non_empty("Sponsor brand name: ")

    lookup_car_sql = "SELECT car_id FROM Car WHERE registration_number = %s"
    lookup_sponsor_sql = "SELECT sponsor_id FROM Sponsor WHERE brand_name = %s"
    delete_sql = "DELETE FROM Car_Sponsor WHERE car_id = %s AND sponsor_id = %s"

    with connection.cursor() as cursor:
        cursor.execute(lookup_car_sql, (registration,))
        car = cursor.fetchone()
        if not car:
            print("Car not found.")
            return

        cursor.execute(lookup_sponsor_sql, (sponsor_name,))
        sponsor = cursor.fetchone()
        if not sponsor:
            print("Sponsor not found.")
            return

        cursor.execute(delete_sql, (car["car_id"], sponsor["sponsor_id"]))
        if cursor.rowcount == 0:
            print("This car does not currently list that sponsor.")
            return

        connection.commit()
        print(f"Sponsor '{sponsor_name}' removed from car {registration}.")


def delete_maintenance_record(connection: pymysql.connections.Connection) -> None:
    """Delete a maintenance entry (DELETE)."""

    registration = prompt_non_empty("Car registration number: ")
    service_date = parse_date_input("Service date (YYYY-MM-DD): ")
    service_type = prompt_non_empty("Service type: ")

    lookup_car_sql = "SELECT car_id FROM Car WHERE registration_number = %s"
    delete_sql = """
        DELETE FROM Maintenance_Record
        WHERE car_id = %s AND service_date = %s AND service_type = %s;
    """

    with connection.cursor() as cursor:
        cursor.execute(lookup_car_sql, (registration,))
        car = cursor.fetchone()
        if not car:
            print("Car not found.")
            return

        cursor.execute(delete_sql, (car["car_id"], service_date, service_type))
        if cursor.rowcount == 0:
            print("No record matched those details.")
            return

        connection.commit()
        print("Maintenance record deleted.")


MENU_ACTIONS: Dict[str, Tuple[str, Callable[[pymysql.connections.Connection], None]]] = {
    "1": ("View race calendar", list_race_calendar),
    "2": ("Show team fleet", show_team_fleet),
    "3": ("Race results with points", race_results_with_points),
    "4": ("Sponsor spend summary", sponsor_spend_summary),
    "5": ("Maintenance history for a car", maintenance_history_for_car),
    "6": ("Driver points leaderboard", top_drivers_leaderboard),
    "7": ("Track utilization report", track_utilization_report),
    "8": ("Strategy board for a race", strategy_board_for_race),
    "9": ("Official assignments lookup", official_assignments_lookup),
    "10": ("Car sponsorship roster", car_sponsorship_roster),
    "11": ("Add maintenance record (INSERT)", add_maintenance_record),
    "12": ("Add pit crew member (INSERT)", add_pit_crew_member),
    "13": ("Update car team assignment (UPDATE)", update_car_team_assignment),
    "14": ("Update sponsor race deal (UPDATE)", update_sponsor_race_deal),
    "15": ("Remove car sponsor (DELETE)", remove_car_sponsor_relationship),
    "16": ("Delete maintenance record (DELETE)", delete_maintenance_record),
}


def main_cli(connection: pymysql.connections.Connection) -> None:
    """Primary menu loop."""

    while True:
        print("\n========== International Racing Championship CLI ==========")
        for option, (label, _) in MENU_ACTIONS.items():
            print(f" {option}. {label}")
        print(" q. Quit")
        choice = input("Select an option: ").strip().lower()

        if choice == "q":
            print("Exiting CLI. Goodbye!")
            break

        action = MENU_ACTIONS.get(choice)
        if not action:
            print("Invalid option. Please try again.")
            continue

        label, handler = action
        print(f"\n>>> {label}")
        try:
            handler(connection)
        except pymysql.Error as exc:
            print(f"Database error: {exc}")
        except KeyboardInterrupt:
            print("\nOperation cancelled by user.")


def main() -> None:
    print("Enter MySQL credentials (they are not stored).")
    host = input(f"Host [{DEFAULT_HOST}]: ").strip() or DEFAULT_HOST
    user = prompt_non_empty("Username: ")
    password = getpass("Password: ")

    connection = get_db_connection(user=user, password=password, host=host, database=DB_NAME)
    if not connection:
        sys.exit(1)

    try:
        main_cli(connection)
    finally:
        connection.close()
        print("Connection closed. 👋")


if __name__ == "__main__":
    main()
