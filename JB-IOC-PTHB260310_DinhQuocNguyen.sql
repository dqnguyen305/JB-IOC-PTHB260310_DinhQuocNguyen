-- 1. Tạo bảng (10 điểm) Tạo 4 bảng Customer , Room , Booking , Payment với cấu trúc vàkiểu dữ liệu hợp lý. Đảm bảo có các khóa chính (PK) và khóa ngoại (FK) để liên kết các bảng.
create table Customer (
	customer_id varchar(5) primary key not null,
	customer_full_name varchar(100) not null,
	customer_email varchar(100) not null unique,
	customer_phone varchar(15) not null,
	customer_address varchar(255) not null
);

create type status_type as enum ('Available', 'Booked');

create table room (
	room_id varchar(5) primary key not null,
	room_type varchar(50) not null,
	room_price decimal(10,2) not null,
	room_status status_type not null,
	room_area int not null
);

create table booking (
	booking_id serial primary key not null,
	customer_id varchar(5) not null references customer(customer_id),
	room_id varchar(5) not null references room(room_id),
	check_in_date date not null,
	check_out_date date not null,
	total_amount decimal(10,2)
);

create table payment (
	payment_id serial primary key not null,
	booking_id int not null references booking(booking_id),
	payment_method varchar(50),
	payment_date date,
	payment_amount decimal(10,2)
);

--2. Chèn dữ liệu (8 điểm) Thêm dữ liệu vào 4 bảng đã tạo:

insert into Customer(customer_id,customer_full_name,customer_email,customer_phone,customer_address) values
('C001','Nguyen Anh Tu','tu.nguyen@example.com','0912345678','Hanoi,Vietnam'),
('C002','Tran Thi Mai','mai.tran@example.com','0923456789','Ho Chi Minh, Vietnam'),
('C003','Le Minh Hoang','hoang.le@example.com','0934567890','Danang, Vietnam'),
('C004','Pham Hoang Nam','nam.pham@example.com','0945678901','Hue, Vietnam'),
('C005','Vu Minh Thu','thu.vu@example.com','0956789012','Hai Phong, Vietnam');

insert into Room(room_id,room_type,room_price,room_status,room_area) values
('R001','Single',100.0,'Available',25),
('R002','Double',150.0,'Booked',40),
('R003','Suite',250.0,'Available',60),
('R004','Single',120.0,'Booked',30),
('R005','Double',160.0,'Available',35);

insert into Booking(customer_id,room_id,check_in_date,check_out_date,total_amount) values
('C001','R001','2025-03-01','2025-03-05',400.0),
('C002','R002','2025-03-02','2025-03-06',600.0),
('C003','R003','2025-03-03','2025-03-07',1000.0),
('C004','R004','2025-03-04','2025-03-08',480.0),
('C005','R005','2025-03-05','2025-03-09',800.0);

insert into Payment(booking_id,payment_method,payment_date,payment_amount) values
(1,'Cash','2025-03-05',400.0),
(2,'Credit Card','2025-03-06',600.0),
(3,'Bank Transfer','2025-03-07',1000.0),
(4,'Cash','2025-03-08',480.0),
(5,'Credit Card','2025-03-09',800.0);

-- 3. Cập nhật dữ liệu (6 điểm) Viết câu lệnh UPDATE để cập nhật lại total_amount trongbảng Booking theo công thức: total_amount = room_price * (số ngày lưu trú).

update booking bk
set total_amount = r.room_price * (bk.check_out_date - bk.check_in_date)
from room r 
where bk.room_id = r.room_id and r.room_status = 'Booked' and bk.check_in_date < current_date;

select * from booking;

-- 4. Xóa dữ liệu (6 điểm) Viết câu lệnh DELETE để xóa các thanh toán trong bảng Paymentnếu

delete from payment 
where payment_method = 'Cash' and payment_amount<500;

select * from payment;

-- 5. Lấy thông tin khách hàng gồm mã khách hàng, họ tên, email, số điện thoại và địachỉ được sắp xếp theo họ tên khách hàng tăng dần.
select customer_id, customer_full_name, customer_email, customer_phone, customer_address
from Customer order by customer_full_name asc;

--6. Lấy thông tin các phòng khách sạn gồm mã phòng, loại phòng, giá phòng và diệntích phòng, sắp xếp theo giá phòng giảm dần.
select room_id, room_type, room_price, room_area 
from Room order by room_area desc;

--7. Lấy thông tin khách hàng và phòng khách sạn đã đặt, gồm mã khách hàng, họ tênkhách hàng, mã phòng, ngày nhận phòng và ngày trả phòng.
select c.customer_id, c.customer_full_name,r.room_id,bk.check_in_date,bk.check_out_date
from customer c join booking bk on c.customer_id=bk.customer_id
join room r on bk.room_id=r.room_id;

--8. Lấy danh sách khách hàng và tổng tiền đã thanh toán khi đặt phòng, gồm mã kháchhàng, họ tên khách hàng, phương thức thanh toán và số tiền thanh toán, sắp xếp theo số tiềnthanh toán giảm dần.
select c.customer_id, c.customer_full_name,p.payment_method, sum(p.payment_amount) as "tong_tien_thanh_toan"
from customer c join booking bk on c.customer_id=bk.customer_id
join payment p on bk.booking_id=p.booking_id
group by c.customer_id,p.payment_method
order by sum(p.payment_amount) desc;

--9. Lấy thông tin khách hàng từ vị trí thứ 2 đến thứ 4 trong bảng Customer được sắp xếptheo tên khách hàng.
select * from customer 
order by customer_full_name asc
limit 3 offset 1;
-- đề không rõ xếp tăng dần hay giảm dần

--10. Lấy danh sách khách hàng đã đặt ít nhất 2 phòng và có tổng số tiền thanh toántrên 1000, gồm mã khách hàng, họ tên khách hàng và số lượng phòng đã đặt.
select c.customer_id,c.customer_full_name,count(*) as "so_phong_da_dat"
from customer c join booking bk on c.customer_id=bk.customer_id
group by c.customer_id
having count(*)>=2 and sum(bk.total_amount) > 1000;

--11. Lấy danh sách các phòng có tổng số tiền thanh toán dưới 1000 , gồm mã phòng, loại phòng, giá phòng và tổng số tiền thanh toán.
select r.room_id, r.room_type, r.room_price, sum(bk.total_amount) as "tong_tien"
from booking bk 
join room r on bk.room_id = r.room_id
group by r.room_id
having sum(bk.total_amount) < 1000;

--12. Lấy danh sách các khách hàng có tổng số tiền thanh toán lớn hơn 1000, gồm mãkhách hàng, họ tên khách hàng, mã phòng, tổng số tiền thanh toán
select c.customer_id,c.customer_full_name,bk.room_id, p.payment_amount
from Customer c join Booking bk on c.customer_id = bk.customer_id
join payment p on bk.booking_id=p.booking_id
where p.payment_amount >= 1000;
-- neu la > 1000 thi khong co gia tri nao

--13. Lấy danh sách các khách hàng Mmã KH, Họ tên, Email, SĐT) có họ tên chứa chữ"Minh" hoặc địa chỉ (address) ở "Hanoi". Sắp xếp kết quả theo họ tên tăng dần.
select customer_id, customer_full_name, customer_email, customer_phone
from customer
where customer_full_name like '%Minh%' or customer_address like '%Hanoi%'
order by customer_full_name asc;

--14. Lấy danh sách tất cả các phòng (Mã phòng, Loại phòng, Giá), sắp xếp theo giáphòng giảm dần. Hiển thị 5 phòng tiếp theo sau 5 phòng đầu tiên (tức là lấy kết quả củatrang thứ 2, biết mỗi trang có 5 phòng).
select room_id, room_type, room_price
from room
order by room_price desc
limit 5 offset 5;
-- du lieu co 5 phong 

--15. Hãy tạo một view để lấy thông tin các phòng và khách hàng đã đặt, với điều kiệnngày nhận phòng nhỏ hơn ngày 2025-03-10. Cần hiển thị các thông tin sau: Mã phòng, Loạiphòng, Mã khách hàng, họ tên khách hàng
create view v_customer_room_booked
as
select r.room_id,r.room_type,c.customer_id,c.customer_full_name
from Room r join Booking b on r.room_id=b.room_id join Customer c on b.customer_id=c.customer_id
where b.check_in_date <'2025-03-10';

select * from v_customer_room_booked;

--16. Hãy tạo một view để lấy thông tin khách hàng và phòng đã đặt, với điều kiện diệntích phòng lớn hơn 30 m². Cần hiển thị các thông tin sau: Mã khách hàng, Họ tên kháchhàng, Mã phòng, Diện tích phòng
create view v_customer_room_area
as
select c.customer_id,c.customer_full_name, r.room_id, r.room_area
from Room r join Booking b on r.room_id=b.room_id join Customer c on b.customer_id=c.customer_id
where r.room_area > 30;
-- neu la >= 30 thi co 4 ban ghi
select * from v_customer_room_area;

--17. Hãy tạo một trigger check_insert_booking để kiểm tra dữ liệu mối khi chèn vàobảng Booking. Kiểm tra nếu ngày đặt phòng mà sau ngày trả phòng thì thông báo lỗi với nộidung “Ngày đặt phòng không thể sau ngày trả phòng được !” và hủy thao tác chèn dữ liệuvào bảng.
create or replace function f_check_insert_booking()
returns trigger as $$
begin
	if new.check_out_date<new.check_in_date then
		raise exception 'Ngày đặt phòng không thể sau ngày trả phòng được!';
	end if;
	return new;
end; $$ language plpgsql;

create or replace trigger check_insert_booking
before insert on Booking
for each row
execute function f_check_insert_booking();

insert into Booking(customer_id,room_id,check_in_date,check_out_date,total_amount) values
('C001','R001','2025-03-10','2025-03-05',400.0);

--18. Hãy tạo một trigger có tên là update_room_status_on_booking để tự động cậpnhật trạng thái phòng thành "Booked" khi một phòng được đặt (khi có bản ghi được INSERTvào bảng Booking).

create or replace function f_update_room_status_on_booking()
returns trigger as $$
begin
	update Room set room_status = 'Booked' 
	where room_id = new.room_id;

	return new;
end; $$ language plpgsql;

create or replace trigger update_room_status_on_booking
before insert on Booking
for each row
execute function f_update_room_status_on_booking();

insert into room values ('R007','Single',120.0,'Available',35);
insert into booking(customer_id,room_id,check_in_date,check_out_date,total_amount) values
('C001','R007','2025-03-10','2025-03-11',120.0);

select * from room;

-- 19. Viết store procedure có tên add_customer để thêm mới một khách hàng với đầyđủ các thông tin cần thiết.
create or replace procedure add_customer(
	p_customer_id varchar(5),
	p_customer_full_name varchar(100),
	p_customer_email varchar(100),
	p_customer_phone varchar(15),
	p_customer_address varchar(255)
)language plpgsql
as $$
begin
	insert into Customer(customer_id,customer_full_name,customer_email,customer_phone,customer_address) values
	(p_customer_id,p_customer_full_name,p_customer_email,p_customer_phone,p_customer_address);
end; $$; 

call add_customer('C006', 'Dinh Quoc Nguyen', 'nguyen.dinh@gmail.com','012345678','Hanoi');
select * from customer;

--20 Hãy tạo một Stored Procedure có tên là add_payment để thực hiện việc thêm một thanh toán mới cho một lần đặt phòng.
create or replace procedure add_payment(
	p_booking_id int,
	p_payment_method varchar(50),
	p_payment_amount decimal(10,2),
	p_payment_date date
)language plpgsql
as $$
begin
	insert into Payment(booking_id,payment_method,payment_date,payment_amount) values
	(p_booking_id,p_payment_method,p_payment_date,p_payment_amount);
end; $$;  

select * from booking;
call add_payment(7,'Cash',120,'2025-03-05');
select * from payment;


