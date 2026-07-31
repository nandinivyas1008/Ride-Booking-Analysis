ride_data database Rides;
use Rides;
describe ride_data;
--- Treated the null vlaues 
select coalesce(`Cancelled Rides by Driver`,0) from ride_data;
select coalesce(`Incomplete Rides`,0) from ride_data;
--- Change the date format
SET SQL_SAFE_UPDATES = 0;
UPDATE ride_data
SET `Date` = STR_TO_DATE(`Date`, '%d-%b-%y');
SET SQL_SAFE_UPDATES = 1;

--- changed the datatypes of the columns
ALTER TABLE ride_data
MODIFY `Date` DATE,
MODIFY `Time` TIME,
MODIFY `Booking ID` VARCHAR(50),
MODIFY `Booking Status` VARCHAR(100),
MODIFY `Customer ID` VARCHAR(50),
MODIFY `Vehicle Type` VARCHAR(30),
MODIFY `Pickup Location` VARCHAR(100),
MODIFY `Drop Location` VARCHAR(100),
MODIFY `Avg VTAT` FLOAT,
MODIFY `Avg CTAT` FLOAT,
MODIFY `Cancelled Rides by Customer` INT,
MODIFY `Reason for cancelling by Customer` VARCHAR(255),
MODIFY `Cancelled Rides by Driver` INT,
MODIFY `Driver Cancellation Reason` VARCHAR(255),
MODIFY `Incomplete Rides` INT,
MODIFY `Incomplete Rides Reason` VARCHAR(255),
MODIFY `Booking Value` DECIMAL(10,2),
MODIFY `Ride Distance` DECIMAL(10,2),
MODIFY `Driver Ratings` FLOAT,
MODIFY `Customer Rating` FLOAT,
MODIFY `Payment Method` VARCHAR(20);

--- Changed the names of the columns from upper case to lower case
ALTER TABLE ride_data
CHANGE `Date` date_col DATE,
CHANGE `Time` time_col TIME,
CHANGE `Booking ID` booking_id VARCHAR(50),
CHANGE `Booking Status` booking_status VARCHAR(50),
CHANGE `Customer ID` customer_id VARCHAR(50),
CHANGE `Vehicle Type` vehicle_type VARCHAR(50),
CHANGE `Pickup Location` pickup_location VARCHAR(150),
CHANGE `Drop Location` drop_location VARCHAR(150),
CHANGE `Avg VTAT` avg_vtat FLOAT,
CHANGE `Avg CTAT` avg_ctat FLOAT,
CHANGE `Cancelled Rides by Customer` cancelled_rides_by_customer INT,
CHANGE `Reason for cancelling by Customer` reason_for_cancelling_by_customer VARCHAR(255),
CHANGE `Cancelled Rides by Driver` cancelled_rides_by_driver INT,
CHANGE `Driver Cancellation Reason` driver_cancellation_reason VARCHAR(255),
CHANGE `Incomplete Rides` incomplete_rides INT,
CHANGE `Incomplete Rides Reason` incomplete_rides_reason VARCHAR(255),
CHANGE `Driver Ratings` driver_ratings FLOAT,
CHANGE `Customer Rating` customer_rating FLOAT,
CHANGE `Payment Method` payment_method VARCHAR(30);
ALTER TABLE ride_data
CHANGE column 'Booking Value' booking_value FLOAT;
CHANGE `Ride Distance` ride_distance DECIMAL(10,2),
CHANGE `Driver Ratings` driver_ratings FLOAT,
CHANGE `Customer Rating` customer_rating FLOAT;

---  Total Booking and Total Revenue
select count(*) as total_booking,
sum(`booking_value`) as total_revenue
from ride_data;

--- Peak booking Hours
select hour(time_col) as hour, count(*) as total_rides
from ride_data 
group by hour
order by total_rides desc;

--- Most common Incomplete ride Reasons (driver)
select `incomplete_rides_reason`,count(*) as total_rides
from ride_data
group by `incomplete_rides_reason` 
order by total_rides desc;

--- Repeated customers(Gives customer behavior insights)
select customer_id, count(*) as total_rides
from ride_data
where customer_id is not null
group by customer_id
having count(*)>1;

--- Peak hour per day (Partition + Rank)
--- Allocate more drivers, increase surge pricing, Optimize operations
select * from (select 'date_col', hour(time_col) as hour,
count(*)as rides, rank() over(partition by  'date_col' 
order by count(*)desc)as rnk
from ride_data
group by 'date_col',hour)
t where rnk=1;


--- Cancellation % per location
with cancel_data AS (select `pickup_location`,COUNT(*) AS total_rides,
sum(case when `booking_status` = 'Cancelled'
 then 1 else 0 end) AS cancelled
from ride_data
group by`pickup_location`)
select *,round(100 * cancelled / total_rides, 2) 
AS cancellation_rate from cancel_data
order by cancellation_rate desc;

--- Incomplete rides analysis

select COUNT(*) AS total_incomplete,
`incomplete_rides_reason`
FROM ride_data
WHERE `incomplete_rides` = 1
GROUP BY `incomplete_rides_reason`
ORDER BY total_incomplete DESC;


--- Cancellation Rate
select count(*) as total_rides,
sum('cancelled_rides_by_customer'+ 'cancelled_rides_by_driver') as total_cancelled,
round(sum('cancelled_rides_by_customer'+ "cancelled_rides_by_driver" )*100.0/count(*),2)as cancel_rate4
from ride_data;


--- Which Pickup Location have the highest waiting time
select pickup_location, round(avg(avg_ctat),2) as avg_customer_wait,
round(avg(avg_vtat),2) as avg_driver_assigment_time
from ride_data 
group by pickup_location
order by avg_customer_wait desc;

--- Peak hours with highest CTAT
select hour(time_col) as hour,
round(avg(avg_ctat),2)  as avg_ctat,
count(*) as rides
from ride_data group by hour(time_col)
order by avg_ctat desc;

--- Relationship between cancellations and CTAT
select booking_status,
round(avg(avg_ctat),2) as avg_ctat,
round(avg(avg_vtat),2) as avg_vtat
from ride_data
group by booking_status;

      





