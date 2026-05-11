CREATE DATABASE hotel_db;
USE hotel_db;
-- DROP DATABASE hotel_db;
SET SQL_SAFE_UPDATES = 0;

/* Tạo các bảng */

-- Bảng Khách hàng
CREATE TABLE Guests (
	id VARCHAR(5) PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(15) NOT NULL UNIQUE
);

-- Bảng Loại phòng
CREATE TABLE Room_Types (
	id VARCHAR(5) PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);

-- Bảng Phòng
CREATE TABLE Rooms (
	id VARCHAR(5) PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    type_id VARCHAR(5) NOT NULL,
    price_per_night DECIMAL(10,2) NOT NULL,
    capacity INT NOT NULL,
    
    FOREIGN KEY (type_id) REFERENCES  Room_Types(id) ON DELETE CASCADE
);

-- Bảng đặt phòng 
CREATE TABLE Reservations (
	id INT PRIMARY KEY AUTO_INCREMENT,
    guest_id VARCHAR(5) NOT NULL, 
    room_id VARCHAR(5) NOT NULL,
    status VARCHAR(20) NOT NULL Check(status IN ('Booked', 'Checked-in', 'Cancelled')),
	check_in_date DATE NOT NULL,
    
    FOREIGN KEY (guest_id) REFERENCES  Guests(id) ON DELETE CASCADE,
    FOREIGN KEY (room_id) REFERENCES  Rooms(id) ON DELETE CASCADE
);

/* Thêm dữ liệu vào bảng */

INSERT INTO Guests 
VALUES
	('G01', 'Lê Văn Tám', 'tam.lv@gmail.com', '0901111111'),
    ('G02', 'Bùi Thị Lan', 'lan.bt@gmail.com', '0902222222'),
    ('G03', 'Đỗ Hữu Trọng', 'trong.dh@gmail.com', '0903333333'),
    ('G04', 'Lý Thanh Hà', 'ha.lt@gmail.com', '0904444444'),
    ('G05', 'Trương Vĩnh Ký', 'ky.tv@gmail.com', '0905555555');

INSERT INTO Room_Types 
VALUES 
	('T01', 'Standard'),
    ('T02', 'Superior'),
    ('T03', 'Deluxe'),
    ('T04', 'Suite');
    
INSERT INTO Rooms
VALUES 
	('R01', 'Phòng 101', 'T01', 500000.00, 2),
    ('R02', 'Phòng 102', 'T01', 500000.00, 2),
    ('R03', 'Phòng 201', 'T02', 800000.00, 2),
    ('R04', 'Phòng 301', 'T03', 1200000.00, 3),
    ('R05', 'Phòng 401', 'T04', 2500000.00, 4);
    
INSERT INTO Reservations
VALUES     
	(1, 'G01', 'R01', 'Booked', '2025-10-01'),
	(2, 'G02', 'R03', 'Checked-in', '2025-10-02'),
	(3, 'G01', 'R02', 'Checked-in', '2025-10-03'),
    (4, 'G04', 'R05', 'Cancelled', '2025-10-02'),
    (5, 'G05', 'R01', 'Booked', '2025-10-05');
    
/* Truy vấn dữ liệu cơ bản */    
    
-- Cập nhật capacity tăng 2 và price_per_night tăng 5% cho phòng 401
UPDATE Rooms
SET capacity = capacity + 2, price_per_night = price_per_night*1.05
WHERE name = "Phòng 401"; 

-- Cập nhật số điện thoại cho khách G03
UPDATE Guests
SET phone = '0999999999'
WHERE id = 'G03'; 

-- Xóa toàn bộ bản gi đặt phòng khi có trạng thái 'Cancelled' và ngày checked-in trước 2025-2-10-03
DELETE
FROM Reservations
WHERE status = 'Cancelled' 
	AND check_in_date < '2025-10-03';
    
-- Liệt kê các phòng có price_per_night từ 800000 đến 2000000 và sức chứa lớn hơn 2
SELECT *
FROM Rooms
WHERE (price_per_night BETWEEN 800000 AND 2000000)
	AND capacity > 2;

-- Lấy thông tin của khách hàng có họ là 'Lê'
SELECT full_name, email
FROM Guests
WHERE full_name LIKE 'Lê%';

-- Hiển thị danh sách đặt phòng sắp xếp theo check_in_date giảm dần
SELECT id, guest_id, check_in_date
FROM Reservations
ORDER BY check_in_date DESC;

-- Lấy ra 3 phòng có giá đắt nhất trong khách sạn
SELECT *
FROM Rooms 
ORDER BY price_per_night DESC
LIMIT 3;

-- Phân trang mỗi trang 2 phòng, lấy ra name và capacity từ Rooms và bỏ qua 2 phòng đầu
SELECT name, capacity
FROM Rooms 
LIMIT 2 
OFFSET 2;

/* Truy vấn dữ liệu nâng cao */

-- Hiển thị danh sách gồm : reservation_id, full_name(khách), room_name(phòng) và check_in_date và chỉ lấy những đơn có trạng thái 'Booked'
SELECT rst.id, g.full_name, r.name, rst.check_in_date 
FROM Reservations rst 
JOIN Guests g ON g.id = rst.guest_id
JOIN Rooms r ON r.id = rst.room_id
WHERE status = 'Booked';

-- Liệt kê tất cả các loại phòng và tên phòng thuộc loại đó, hiển thị cả những lại phòng chưa có phòng nào
SELECT rt.name, r.name 
FROM Room_Types rt
INNER JOIN Rooms r ON rt.id = r.type_id;

-- Lấy thông tin chi tiết cá phòng có giá mỗi đêm nhỏ hơn giá tring bình của tất cả các phòng trong khách sạn
SELECT id, name, price_per_night
FROM Rooms 
WHERE price_per_night < (SELECT AVG(price_per_night) FROM Rooms);

-- Hiển thị full_name và phone của những khách hàng đã từng đặt phòng 101(R01)
SELECT g.full_name, g.phone
FROM Guests g
JOIN Reservations rst ON g.id = rst.guest_id
WHERE room_id = 'R01';
    
-- Tính tổng và số lượng đặt phòng theo từng trạng thái 
SELECT status, COUNT(*) Total_Reservations 
FROM Reservations
GROUP BY status;

-- Hiển thị tên khách hàng có từ 2 lượt đặt trở lên
SELECT g.full_name
FROM Guests g
JOIN Reservations rst ON g.id = rst.guest_id
GROUP BY full_name
HAVING COUNT(full_name) >= 2; 

    

    


    
    
    