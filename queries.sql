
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


SELECT 
    v.name AS vehicle_name,
    COUNT(b.booking_id) AS total_bookings
FROM bookings b
INNER JOIN vehicles v ON b.vehicle_id = v.vehicle_id
GROUP BY v.name
HAVING COUNT(b.booking_id) > 2;