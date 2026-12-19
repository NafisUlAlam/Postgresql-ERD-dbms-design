-- Database: PostgreSQL
-- Tables used: users, events, bookings


--query 1
--using inner joins on bookings, events and users to get 
--booking details along with user name and event title.
select b.id as "booking_id",
  u.name as "attendee_name",
  b.event_id as "event_id",
  e.title as "event_title",
  b.tickets_booked as "tickets_booked",
  b.total_price as "total_price",
  b.status as "status"
  
  from bookings b  inner join events e on b.event_id = e.id inner join users u on b.attendee_id = u.id
  order by b.id;


--query 2
-- using NOT EXISTS along with correlated subquery to get events that have no bookings
-- we considered 'cancelled' booking as valid bookings.
select e.id as "event_id", e.title, e.category from events e
where not exists (
  select 1 from bookings b
  where b.event_id = e.id
)

order by e.id;



--query 3
-- got all the 'tech' events starting from february 01, 2027 09:00:00 with atleast one available 
-- seat
select id as "event_id", title, available_seats, price 
from events
where date >= '2027-02-01 09:00:00+06' and available_seats > 0 and category = 'tech'
order by date, id;

--query 4
--got the total tickets sold, revenue based on confirmed booking status with atleast 3 bookings
select b.event_id, e.title, 
  count(b.event_id) as "confirmed_bookings", 
  sum(b.tickets_booked) as "tickets_sold",
  sum(b.total_price) as revenue
from bookings b join events e on b.event_id = e.id
where b.status = 'confirmed' 
group by b.event_id, e.title
having count(b.event_id) >= 3
order by sum(b.total_price) desc, b.event_id;

