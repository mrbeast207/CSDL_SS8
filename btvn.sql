create database sa;
use sa;
set sql_safe_updates=1;
set sql_safe_updates=0;
create table Customers (
customer_id VARCHAR(10) primary key,
full_name VARCHAR(100) NOT NULL,
license_no VARCHAR(20) NOT NULL UNIQUE,
phone VARCHAR(15) NOT NULL,
address VARCHAR(200) not null
);
create table Staffs  (
staff_id VARCHAR(10) primary key,
full_name VARCHAR(100) NOT NULL,
branch VARCHAR(50) NOT NULL ,
salary_base DECIMAL(15, 2) check(salary_base >= 0) not null,
performance_score DECIMAL(3, 2) DEFAULT 0 check(performance_score between 0 and 5)
);
create table Rentals   (
 rental_id INT primary key auto_increment,
customer_id VARCHAR(10) ,
staff_id VARCHAR(10)  ,
rental_date TIMESTAMP not null,
return_date TIMESTAMP NOT NULL,
status ENUM('Booked', 'PickedUp', 'Returned', 'Cancelled'),
foreign key(customer_id) references Customers(customer_id),
foreign key(staff_id) references Staffs(staff_id)
);
create table Payments   (
 payment_id int primary key auto_increment,
rental_id int ,
payment_method VARCHAR(50) NOT NULL ,
payment_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
amount DECIMAL(15, 2) check (amount >=0),
foreign key(rental_id) references Rentals(rental_id)
);
INSERT INTO Customers (customer_id, full_name, license_no, phone, address) VALUES
('C001', 'Nguyen Van An', 'L-001234567', '0901234567', '123 Le Loi, Ha Noi'),
('C002', 'Tran Thi Binh', 'L-002345678', '0912345678', '456 Nguyen Hue, Da Nang'),
('C003', 'Le Van Cuong', 'L-003456789', '0923456789', '789 Vo Van Kiet, Ho Chi Minh'),
('C004', 'Pham Thi Dung', 'L-004567890', '0934567890', '101 Hung Vuong, Can Tho'),
('C005', 'Hoang Van Em', 'L-005678901', '0945678901', '202 Tran Hung Dao, Hai Phong');
INSERT INTO Staffs (staff_id, full_name, branch, salary_base, performance_score) VALUES
('S001', 'Nguyen Manh Hiep', 'Chi nhanh Ha Noi', 10000000.00, 4.5),
('S002', 'Tran Lan Anh', 'Chi nhanh Da Nang', 12000000.00, 4.4),
('S003', 'Le Hung Cuong', 'Chi nhanh Ho Chi Minh', 15000000.00, 3.0),
('S004', 'Pham Hoa Mai', 'Chi nhanh Can Tho', 11000000.00, 3.6),
('S005', 'Dinh Nam Phong', 'Chi nhanh Hai Phong', 13000000.00, 2.4);
INSERT INTO Rentals (customer_id, staff_id, rental_date, return_date, status) VALUES
('C001', 'S001', '2026-04-01 08:00:00', '2026-04-05 17:00:00', 'Returned'),
('C002', 'S002', '2022-04-05 09:00:00', '2025-04-10 10:00:00', 'Returned'),
('C003', 'S003', '2022-04-10 10:00:00', '2023-04-15 12:00:00', 'Cancelled'),
('C004', 'S004', '2022-04-15 08:30:00', '2023-04-20 09:00:00', 'PickedUp'),
('C005', 'S005', '2024-10-20 14:00:00', '2024-10-25 15:00:00', 'Booked');
INSERT INTO Payments (rental_id, payment_method, payment_date, amount) VALUES
(1, 'Credit Card', '2026-04-05 17:05:00', 5000000.00),
(2, 'Cash', '2026-04-10 10:30:00', 6000000.00),
(3, 'Credit Card', '2026-04-15 12:15:00', 7500000.00),
(4, 'Credit Card', '2026-04-16 09:00:00', 4000000.00),
(5, 'Cash', '2026-04-20 14:30:00', 3000000.00);
update Customers 
set address = "Lien Chieu, Da Nang"
where customer_id = 'C003';
update Staffs
set salary_base = salary_base * 1.1 ,performance_score = 4.8
where staff_id = 'S002';
DELETE FROM Payments
WHERE rental_id IN (
    SELECT rental_id FROM Rentals
    WHERE status = 'Cancelled' AND return_date < '2024-01-01'
);
DELETE FROM Rentals
WHERE status = 'Cancelled' AND return_date < '2024-01-01';
alter table Customers 
modify column address
VARCHAR(200) not null default  "Unknown";
alter table Staffs
add column email VARCHAR(100) unique ;
update Payments 
set amount = amount - amount*0.05
where payment_method = 'Cash';
select * from Payments;
ALTER TABLE Rentals
ADD CONSTRAINT return_date CHECK (return_date >= rental_date);
select * from Staffs
where performance_score > 4.0 and branch = 'Chi nhanh Ha Noi' ;

select * from Customers
where full_name like '%Hoang%' and phone is not null;

select rental_id ,rental_date,status from Rentals
order by rental_date desc;
select * from Payments
where payment_method = 'Credit Card'
order by payment_date
limit 3;
select staff_id,full_name from Staffs
limit 2 offset 3;
select * from Payments
where amount between 1000000 and 5000000;
select * from Rentals
where rental_date between '2024-10-01' and '2024-10-31' ;
select distinct branch
from Staffs;
select * from Staffs
where branch in ('Chi nhanh Ha Noi','Chi nhanh Da Nang');
select * from Customers
where license_no is null;
select rental_id,c.full_name,s.full_name,status from Rentals as r
join Customers as c
on c.customer_id = r.customer_id
join Staffs as s
on s.staff_id=r.staff_id
where status = 'PickedUp';
 -- 12
 select s.staff_id,s.full_name from Staffs as s
 left join Rentals as r
 on s.staff_id = r.staff_id;
 -- 13
 select payment_method, sum(amount) as tong_tien from Payments
 group by payment_method;
 -- 14 
select s.staff_id, s.full_name, COUNT(r.rental_id) as total_rentals
from Staffs as s
join Rentals as r 
on s.staff_id = r.staff_id
group by s.staff_id, s.full_name
having COUNT(r.rental_id) > 2;
-- 15
select * from Staffs
where salary_base > (select avg(salary_base) from Staffs );
-- 16 
select c.full_name, SUM(p.amount) as total_spent
from Customers c
join Rentals r on c.customer_id = r.customer_id
join Payments p on r.rental_id = p.rental_id
where r.status = 'Returned'
group by c.customer_id, c.full_name; 
-- 17
select r.rental_id,c.full_name as customer_name,s.full_name as staff_name,p.payment_method,p.amount FROM Rentals as r
join Customers as c 
on r.customer_id = c.customer_id
join Staffs s on r.staff_id = s.staff_id
join Payments p on r.rental_id = p.rental_id; 
