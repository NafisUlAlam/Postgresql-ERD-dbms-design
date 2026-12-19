# EventHive Event Booking System

EventHive is a PostgreSQL database project for managing events, users and ticket bookings.

## Project Overview

EventHive is a PostgreSQL database project for an event booking platform.  
It stores users, events and bookings, and answers practical questions such as which bookings belong to each event, which events have never received a booking, which upcoming tech events still have seats available, and how many tickets and how much revenue each event has generated.

The project demonstrates relational database design (primary keys, foreign keys and constraints) together with four core SQL query techniques: joins, existence checks, filtering and grouping.

---

## Design Considerations

- The database has three tables: `users`, `events` and `bookings`.
- A user can have the `attendee` or `organizer` role. The default role is `attendee`.
- An organizer can create multiple events, and each event belongs to one organizer.
- A user can book the same event more than once. Therefore, `(event_id, attendee_id)` is not unique in the bookings table.
- An organizer can book events, but cannot book an event that they organize. This is a business rule that must be enforced in the booking logic.
- Event capacity must be positive, and available seats must remain between zero and total capacity.
- New events start with all seats available. When loading sample data, the supplied `available_seats` values are preserved.
- Ticket prices can be zero but cannot be negative. Monetary values use `NUMERIC(10, 2)`.
- A booking stores its `total_price` at booking time. Later changes to an event's ticket price do not change earlier booking totals.
- A booking starts as `confirmed` and may later become `cancelled`. Cancelled bookings remain in the booking history.
- Confirmed bookings reduce available seats. Cancelling a confirmed booking restores those seats.
- Cancelled bookings are excluded from ticket sales and revenue reports.
- Passwords are stored as hashes, never as plain text.
- All three tables have `created_at` and `updated_at` timestamps. The `updated_at` value is refreshed whenever a row is updated.
- SQL keywords are written in UPPERCASE and table aliases are used to keep queries readable.

---

## Database Tables

### Users Table

Stores the accounts registered on the platform.

Attributes:

- `id` (Primary Key, manually assigned integer)
- `name` (required)
- `email` (Unique, required)
- `password` (required, hashed)
- `role` (`attendee` or `organizer`, default `attendee`)
- `created_at`, `updated_at`

### Events Table

Stores the events created by organizers.

Attributes:

- `id` (Primary Key, manually assigned integer)
- `title` (required, not unique because different events can share a title)
- `description` (required)
- `category` (required)
- `date` (required date and time, stored with time zone)
- `location` (required)
- `total_seats` (greater than 0)
- `available_seats` (between 0 and `total_seats`)
- `price` (0 or more, two decimal places)
- `organizer_id` (Foreign Key referencing Users)
- `created_at`, `updated_at`

### Bookings Table

Stores every ticket booking and its status.

Attributes:

- `id` (Primary Key, manually assigned integer)
- `event_id` (Foreign Key referencing Events)
- `attendee_id` (Foreign Key referencing Users)
- `tickets_booked` (at least 1)
- `total_price` (0 or more, two decimal places; fixed at booking time)
- `status` (`confirmed` or `cancelled`, default `confirmed`)
- `created_at`, `updated_at`

---

## Table Relationships

| Relationship                      | Cardinality | Meaning                                                                                                                                 |
| --------------------------------- | :---------: | --------------------------------------------------------------------------------------------------------------------------------------- |
| Users → Events                    |     1:N     | One organizer can create multiple events. Each event belongs to one organizer.                                                          |
| Users → Bookings                  |     1:N     | One user can make multiple bookings. Each booking belongs to one user.                                                                  |
| Events → Bookings                 |     1:N     | One event can have multiple bookings. Each booking refers to one event.                                                                 |
| Users ↔ Events (through Bookings) |     M:N     | Users can book many events, and an event can be booked by many users. The `bookings` table stores the relationship and booking details. |

---

## ERD

[EventHive ERD](https://drawsql.app/teams/nafis-workspace/diagrams/event-booking)

---

## queries.sql Explanation

All four required queries are written in the `queries.sql` file, in order, and each one is labelled with a comment.

### Query 1: INNER JOIN

**Requirement:**  
Show booking information together with the related event and user information, using the required columns and ordering from the assignment.

**Explanation:**  
The `bookings` table is joined to `events` through `event_id` and to `users` through `attendee_id`.  
`INNER JOIN` returns bookings that have matching event and user records. The foreign keys ensure that each booking refers to an existing event and user.

### Query 2: NOT EXISTS

**Requirement:**  
Find events that have never received a booking. An event with only cancelled bookings still has booking history.

**Explanation:**  
For each event, the correlated subquery checks whether any row in `bookings` has the same `event_id`.  
`NOT EXISTS` keeps an event only when no matching booking row exists.  
There is deliberately no status condition in the subquery: a cancelled booking is still part of the event's booking history.

### Query 3: WHERE

**Requirement:**  
Find events in the `tech` category that have at least one available seat and start on or after `2027-02-01 09:00:00+06`. Return the event ID, title, available seats and price.

**Explanation:**  
`WHERE` filters the events using three conditions joined with `AND`: the category must be `tech`, `available_seats` must be greater than zero, and the event date must be at or after the fixed Dhaka-time cutoff.  
The fixed timestamp makes the query independent of the day on which it is executed.  
`ORDER BY` sorts by event start time first and event ID second, both ascending.

### Query 4: GROUP BY and HAVING

**Requirement:**  
Report only events with more than two confirmed bookings. Show the event ID, title, number of confirmed bookings, total tickets sold and revenue from confirmed bookings.

**Explanation:**  
`WHERE` removes cancelled bookings before aggregation, so they do not contribute to ticket sales or revenue.  
`GROUP BY` uses both event ID and title. Grouping by event ID keeps different events with the same title separate.  
`COUNT` calculates the number of confirmed booking records, while `SUM(tickets_booked)` calculates the total number of tickets sold and `SUM(total_price)` calculates confirmed-booking revenue.  
`HAVING COUNT(...) >= 3` keeps only events with more than two confirmed bookings.  
The result is sorted by revenue (highest first), then by event ID (smallest first).

---

## Key Features

- Three-table relational design with primary keys and foreign keys
- User roles and booking statuses restricted with `CHECK` constraints
- Event capacity and available-seat validation
- Support for free events and two-decimal monetary amounts
- Booking-time price snapshots, so later event price changes do not affect earlier bookings
- Booking history retained when a booking is cancelled
- Confirmed-only ticket sales and revenue reporting
- Automatic `created_at` and `updated_at` timestamps
- Use of `INNER JOIN`, `NOT EXISTS`, `WHERE`, `GROUP BY`, `HAVING`, `COUNT` and `SUM`

---

## Viva Video

[viva video](https://drive.google.com/drive/folders/1MT2gzSEkH5zXKJPEZg0FDfcV63lVrDhx?usp=sharing)

---

## Conclusion

EventHive demonstrates how an event booking platform can be modelled with three related PostgreSQL tables. It applies relational constraints and SQL queries to retrieve booking history, identify events without bookings, filter available tech events and report confirmed ticket sales and revenue.
