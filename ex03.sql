CREATE DATABASE IF NOT EXISTS rikkei_clinic_db_03;
USE rikkei_clinic_db_03;

-- 1. TẠO BẢNG DỮ LIỆU
-- Bảng lưu trữ thông tin khoa (Dùng cho bài Báo cáo tài chính)
CREATE TABLE departments (
    department_id INT PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL
);

-- Bảng lưu trữ thông tin bệnh nhân 
CREATE TABLE patients (
    patient_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    age INT NOT NULL,
    phone VARCHAR(15) NOT NULL,
    room_number VARCHAR(10),
    hiv_status VARCHAR(20),
    mental_health_history TEXT,
    department_id INT,
    FOREIGN KEY (department_id) REFERENCES departments(department_id)
);

-- Bảng lưu trữ hóa đơn (Dùng cho bài Báo cáo tài chính)
CREATE TABLE invoices (
    invoice_id INT PRIMARY KEY,
    patient_id INT,
    amount DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id)
);

-- Bảng lưu trữ kho dược (Dùng cho bài Tối ưu kho dược phẩm)
CREATE TABLE pharmacy_inventory (
    inventory_id INT PRIMARY KEY AUTO_INCREMENT,
    drug_name VARCHAR(255) NOT NULL,
    batch_number VARCHAR(50) NOT NULL,
    expiry_date DATE NOT NULL,
    quantity INT NOT NULL
);

-- Bảng lưu trữ bệnh án tập trung (Dùng cho bài Data Masking)
CREATE TABLE medical_records (
    record_id INT PRIMARY KEY AUTO_INCREMENT,
    patient_name VARCHAR(100) NOT NULL,
    diagnosis TEXT NOT NULL, 
    total_cost DECIMAL(10,2) NOT NULL, 
    paid_amount DECIMAL(10,2) DEFAULT 0
);

-- Bảng lưu vết sinh tồn (Dùng cho bài ER Dashboard)
CREATE TABLE vitals_logs (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT,
    heart_rate INT CHECK (heart_rate > 0),
    record_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id)
);

-- 2. CHÈN DỮ LIỆU MẪU
-- Insert Khoa
INSERT INTO departments (department_id, department_name) VALUES 
(1, 'Khoa Noi'), 
(2, 'Khoa Ngoai');

-- Insert Bệnh nhân (3 người này sẽ dùng test toàn bộ các bài)
INSERT INTO patients (patient_id, full_name, age, phone, room_number, hiv_status, mental_health_history, department_id) VALUES
(1, 'Nguyen Van A', 45, '0901234567', '101A', 'Negative', 'None', 1),
(2, 'Tran Thi B', 30, '0912345678', '102B', 'Positive', 'Depression 2020', 1),
(3, 'Le Hoang C', 50, '0923456789', '103A', 'Negative', 'Anxiety', 2);

-- Insert Hóa đơn
INSERT INTO invoices (invoice_id, patient_id, amount) VALUES 
(101, 1, 500000), 
(102, 2, 300000), 
(103, 3, 1000000);

-- Insert Kho dược phẩm
INSERT INTO pharmacy_inventory (drug_name, batch_number, expiry_date, quantity) VALUES
('Paracetamol', 'B001', '2026-12-31', 500),
('Amoxicillin', 'B002', '2025-10-15', 300),
('Ibuprofen', 'B003', '2027-01-20', 1000),
('Paracetamol', 'B004', '2025-08-01', 200);

-- Insert Bệnh án tập trung
INSERT INTO medical_records (patient_name, diagnosis, total_cost, paid_amount) VALUES 
('Nguyen Van A', 'Nhiem trung duong ruot', 1500000, 500000),
('Tran Thi B', 'Giai phau tham my', 50000000, 50000000),
('Le Hoang C', 'Viem da co dia', 2000000, 0);

-- Insert Dữ liệu sinh tồn cho bài ER Dashboard
-- BN1 có 2 lần đo, lần đo cuối nhịp tim 130
INSERT INTO vitals_logs (patient_id, heart_rate, record_time) VALUES 
(1, 80, '2026-05-14 08:00:00'),
(1, 130, '2026-05-14 08:15:00');

-- BN2 có 1 lần đo, nhịp tim 75
INSERT INTO vitals_logs (patient_id, heart_rate, record_time) VALUES 
(2, 75, '2026-05-14 08:10:00');


-- phân tích input data

-- bảng departments:
-- department_id
-- department_name

-- bảng patients:
-- patient_id
-- department_id

-- bảng invoices:
-- patient_id
-- amount


-- giải pháp:
-- dùng join để liên kết bảng
-- dùng count() để đếm số bệnh nhân
-- dùng sum() để tính tổng doanh thu
-- dùng group by để gom nhóm theo khoa


create view department_revenue_view as
select 
    d.department_id,
    d.department_name,
    count(distinct p.patient_id) as total_patients,
    sum(i.amount) as total_revenue
from departments d join patients p on d.department_id = p.department_id
					join invoices i on p.patient_id = i.patient_id
group by d.department_id, d.department_name;


select * from department_revenue_view;


-- kiểm thử bẫy dữ liệu
update department_revenue_view
set total_revenue = 99999999
where department_id = 1;


-- kết quả mong đợi:
-- mysql sẽ báo lỗi:
-- the target table department_revenue_view
-- of the update is not updatable

-- vì view chứa:
-- group by
-- sum()
-- count()

-- => aggregate view không cho phép update