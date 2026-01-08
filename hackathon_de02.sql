create database quan_ly_bao_hiem;
use quan_ly_bao_hiem;
-- bảng customers
CREATE TABLE customers (
    customer_id VARCHAR(10) PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) NOT NULL UNIQUE,
    address VARCHAR(200) NOT NULL
);
-- bảng nv bảo hiểm
CREATE TABLE insuranceAgents (
    agent_id VARCHAR(10) PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    region VARCHAR(50) NOT NULL,
    years_of_experience INT CHECK (years_of_experience >= 0),
    commission_rate DECIMAL(5 , 2 ) CHECK (commission_rate >= 0)
);
-- bảng hợp đổng bảo hiểm
create table policies (
    policy_id int auto_increment primary key,
    customer_id varchar(10),
    agent_id varchar(10),
    start_date timestamp not null,
    end_date timestamp not null,
    status enum('Active', 'Expired', 'Cancelled'),
    foreign key (customer_id) references customers(customer_id),
    foreign key (agent_id) references insuranceagents(agent_id)
);
-- bảng chi trả bồi thường
create table claimpayments (
    payment_id int auto_increment primary key,
    policy_id int,
    payment_method varchar(50) not null,
    payment_date timestamp default current_timestamp,
    amount decimal(15,2) check (amount >= 0),
    foreign key (policy_id) references policies(policy_id)
);
-- dữ liệu customers
insert into customers values
('C001', 'Nguyen Van An', '0912345678', 'Hanoi, Vietnam'),
('C002', 'Tran Thi Binh', '0923456789', 'Ho Chi Minh, Vietnam'),
('C003', 'Le Minh Chau', '0934567890', 'Da Nang, Vietnam'),
('C004', 'Pham Hoang Duc', '0945678901', 'Can Tho, Vietnam'),
('C005', 'Vu Thi Hoa', '0956789012', 'Hai Phong, Vietnam');
-- dữ liệu insuranceAgents
insert into insuranceagents values
('A001', 'Nguyen Van Minh', 'Mien Bac', 10, 5.50),
('A002', 'Tran Thi Lan', 'Mien Nam', 15, 7.00),
('A003', 'Le Hoang Nam', 'Mien Trung', 8, 4.50),
('A004', 'Pham Quang Huy', 'Mien Tay', 20, 8.00),
('A005', 'Vu Thi Mai', 'Mien Bac', 5, 3.50);
-- dữ liệu Policies
insert into policies (policy_id, customer_id, agent_id, start_date, end_date, status) values
(1, 'C001', 'A001', '2024-01-01 08:00:00', '2025-01-01 08:00:00', 'Active'),
(2, 'C002', 'A002', '2024-02-01 09:30:00', '2025-02-01 09:30:00', 'Active'),
(3, 'C003', 'A003', '2023-03-02 10:00:00', '2024-03-02 10:00:00', 'Expired'),
(4, 'C004', 'A004', '2024-05-02 14:00:00', '2025-05-02 14:00:00', 'Active'),
(5, 'C005', 'A005', '2024-06-03 15:30:00', '2025-06-03 15:30:00', 'Cancelled');
-- dữ liệu ClaimPayments
insert into claimpayments (payment_id, policy_id, payment_method, payment_date, amount) values
(1, 1, 'Bank Transfer', '2024-05-01 08:45:00', 5000000.00),
(2, 2, 'Bank Transfer', '2024-06-01 10:00:00', 7500000.00),
(3, 4, 'Cash', '2024-08-02 15:00:00', 2000000.00),
(4, 1, 'Bank Transfer', '2024-09-04 11:00:00', 3000000.00),
(5, 3, 'Credit Card', '2023-10-05 14:00:00', 1500000.00);
-- câu lệnh thay đổi địa chỉ của khách hàng có customer_id = 'C002' thành "District 1, Ho Chi Minh City".
update customers set address = 'District 1, Ho Chi Minh City' where customer_id = 'C002';
-- Thay đổi trạng thái nhân viên
update insuranceAgents set years_of_experience = years_of_experience + 2, commission_rate = commission_rate + 1.5 where agent_id = 'A001';
-- Xóa dữ liệu có điều kiện
delete from policies where status = 'Cancelled' and start_date < '2024-06-15';
-- danh sách các nhân viên bảo hiểm 
select agent_id, full_name, region from insuranceAgents where years_of_experience > 8;
-- thông tin customer_id, full_name, phone của những khách hàng có tên chứa từ khóa "Nguyen"
select customer_id, full_name, phone from customers where full_name like '%Nguyen%';
-- danh sách tất cả các hợp đồng gồm: policy_id, start_date, status, sắp xếp theo ngày bắt đầu (start_date) giảm dần.
select policy_id, start_date, status from policies order by start_date desc;
-- thông tin 3 bản ghi đầu tiên trong bảng ClaimPayments có phương thức thanh toán là 'Bank Transfer'
select *  from claimpayments where payment_method = 'Bank Transfer' limit 3;
-- Hiển thị thông tin bảng InsuranceAgents, bỏ qua 2 bản ghi đầu tiên và lấy 3 bản ghi tiếp theo
select agent_id, full_name from insuranceagents limit 3 offset 2;
-- danh sách hợp đồng từ bảng Customers, từ bảng InsuranceAgents và status. Chỉ lấy những hợp đồng có trạng thái là 'Active'.
select p.policy_id, c.full_name as customer_name, a.full_name as agent_name, p.status from policies p
join customers c on p.customer_id = c.customer_id
join insuranceagents a on p.agent_id = a.agent_id
where p.status = 'Active';
-- Liệt kê tất cả các nhân viên trong hệ thống
select a.agent_id, a.full_name as agent_name, p.policy_id from insuranceagents a
left join policies p on p.agent_id = a.agent_id;
-- Tính tổng tiền bồi thường
select payment_method, sum(amount) as total_payout from claimpayments group by payment_method;
-- Thống kê số lượng hợp đồng mà mỗi nhân viên đã ký.
select a.agent_id, a.full_name, count(p.policy_id) as total_policies from insuranceagents a
join policies p on a.agent_id = p.agent_id
group by a.agent_id, a.full_name
having count(p.policy_id) >= 1;
-- thông tin chi tiết các nhân viên có mức hoa hồng cao hơn mức hoa hồng trung bình của tất cả các nhân viên.
select agent_id, full_name, commission_rate from insuranceagents
where commission_rate >( select avg(commission_rate) from insuranceagents);
-- Hiển thị customer_id và full_name của những khách hàng đã từng có yêu cầu bồi thường (Claim) với số tiền lớn hơn 5.000.000
select distinct c.customer_id, c.full_name from customers c
join policies p on c.customer_id = p.customer_id
join claimpayments cp on p.policy_id = cp.policy_id
where cp.amount > 5000000;
-- Hiển thị thông tin tổng hợp của tất cả các đợt chi trả bồi thường.
select p.policy_id, c.full_name as customer_name, a.full_name as agent_name, cp.payment_method, cp.amount from claimpayments cp
join policies p on cp.policy_id = p.policy_id
join customers c on p.customer_id = c.customer_id
join insuranceagents a on p.agent_id = a.agent_id;



