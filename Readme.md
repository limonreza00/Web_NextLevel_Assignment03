# Vehicle Rental Database Assignment 03

**Project Overview**

This project contains a PostgreSQL schema and seed data for a simple vehicle rental system. The SQL in `queries.sql` creates enum types, tables (`users`, `vehicles`, `bookings`), and inserts sample data used for development and testing.

---

## Files

- `queries.sql` Schema (DROP/CREATE), seed data (INSERT), and a set of sample SELECT queries used for the assignment.
- `readme.md` This file: project description, setup, and explanations of the queries with example outputs.

---

## Schema summary

**ENUM types**

- `user_role`: `admin`, `customer`
- `vehicle_type`: `car`, `truck`, `bike`
- `vehicle_status`: `available`, `rented`, `maintenance`
- `booking_status`: `confirmed`, `cancelled`, `completed`, `pending`

**Tables**

- `users` `user_id`, `name`, `email` (unique), `password`, `phone`, `role`
- `vehicles` `vehicle_id`, `name`, `type`, `model`, `registration_number` (unique), `rental_price`, `status`
- `bookings` `booking_id`, `user_id` (FK users), `vehicle_id` (FK vehicles), `start_date`, `end_date`, `status`, `total_cost`

> Note: `ON DELETE CASCADE` is used for the foreign keys so related bookings are removed automatically when a user or vehicle is deleted.

---

## Assignment queries (with explanation & expected results)

Below are the queries from `queries.sql`, each followed by a concise explanation and an example of what you should expect when running them against the included seed data.

### 1) List bookings with customer and vehicle names

```sql
SELECT
    booking_id,
    u.name AS customer_name,
    v.name AS vehicle_name,
    start_date,
    end_date,
    b.status
FROM bookings AS b
JOIN users AS u ON b.user_id = u.user_id
JOIN vehicles AS v ON b.vehicle_id = v.vehicle_id;
```

- **What it does:** Joins `bookings` to `users` and `vehicles` to show human-readable names for each booking.
- **Expected result (example rows):** You will see rows like (booking_id, customer_name, vehicle_name, start_date, end_date, status) such as `(1, 'Alice', 'Honda Civic', '2023-10-01', '2023-10-05', 'completed')`.

---

### 2) Find vehicles that have never been booked

```sql
SELECT
    v.vehicle_id,
    v.name,
    v.type,
    v.model,
    v.registration_number,
    v.rental_price,
    v.status
FROM vehicles v
WHERE NOT EXISTS (
    SELECT *
    FROM bookings b
    WHERE b.vehicle_id = v.vehicle_id
);
```

- **What it does:** Returns vehicles for which no matching row exists in `bookings` i.e., never booked.
- **Expected result:** A list of vehicles that do not appear in any booking; depending on the seed data, you may see vehicles that have `status` 'available' or 'maintenance'. Example: a vehicle with `vehicle_id` that has no bookings.

---

### 3) List available cars only

```sql
SELECT
    vehicle_id,
    name,
    type,
    model,
    registration_number,
    rental_price,
    status
FROM vehicles
WHERE status = 'available'
  AND type = 'car';
```

- **What it does:** Filters `vehicles` to show only rows where `status` is `'available'` and `type` is `'car'`.
- **Expected result:** A list of cars currently available for rent (e.g., `Toyota Corolla`, `Honda Civic`, `Suzuki Swift`, `Nissan Sunny` depending on seed data).

---

### 4) Vehicles with more than 2 bookings

```sql
SELECT
    v.name AS vehicle_name,
    COUNT(b.booking_id) AS total_bookings
FROM bookings b
INNER JOIN vehicles v ON b.vehicle_id = v.vehicle_id
GROUP BY v.name
HAVING COUNT(b.booking_id) > 2;
```

- **What it does:** Aggregates bookings by vehicle name and returns only vehicles with more than 2 bookings.
- **Expected result:** Vehicles that are popular (i.e., `total_bookings` > 2). With the provided sample data (10 bookings across multiple vehicles), you may or may not have any vehicle with >2 bookings check the output to see whether the query returns rows.

---

## Running the SQL

1. Create a database:

```bash
createdb vehicle_rental_db
```

2. Run `queries.sql`:

```bash
psql -d vehicle_rental_db -f queries.sql
```

3. Execute the example SELECT queries in your SQL client (psql, pgAdmin, DBeaver, etc.) to validate results.

---

## Notes & Good Practices

- Seed passwords are plain text for demonstration only; **use hashed passwords** in real applications.
- To avoid double-booking in a production system, implement transactional checks (e.g., check availability inside a transaction or use row locking).
- Add indexes on frequently filtered columns if you need to scale (e.g., `bookings(start_date, end_date)` or `vehicles(status)`).
