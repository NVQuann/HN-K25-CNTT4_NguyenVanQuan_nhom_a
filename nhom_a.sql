-- D1. TAO BANG

CREATE TABLE Categories (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL,
    description TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(150) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    phone VARCHAR(20),
    address TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    category_id INT NOT NULL,
    product_name VARCHAR(200) NOT NULL,
    price DECIMAL(15,2) NOT NULL,
    stock_qty INT NOT NULL DEFAULT 0,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (category_id) REFERENCES Categories(category_id)
);

CREATE TABLE Orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    status ENUM('Pending','Paid','Cancelled') NOT NULL DEFAULT 'Pending',
    shipping_name VARCHAR(150) NOT NULL,
    shipping_phone VARCHAR(20),
    shipping_address TEXT NOT NULL,
    total_money DECIMAL(15,2) NOT NULL DEFAULT 0,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES Users(user_id)
);

CREATE TABLE Order_Details (
    detail_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    product_name VARCHAR(200) NOT NULL,
    unit_price DECIMAL(15,2) NOT NULL,
    quantity INT NOT NULL,
    subtotal DECIMAL(15,2) GENERATED ALWAYS AS (unit_price * quantity) STORED,
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES Products(product_id)
);


-- D2. DU LIEU MAU

INSERT INTO Categories (category_name, description) VALUES
('Electronics', 'Thiet bi dien tu'),
('Fashion', 'Thoi trang'),
('Books', 'Sach'),
('Home & Living', 'Do gia dung'),
('Sports', 'The thao');

INSERT INTO Users (full_name, email, phone, address) VALUES
('Nguyen Van An', 'an@email.com', '0901111111', 'Ha Noi'),
('Tran Thi Bich', 'bich@email.com', '0902222222', 'Ho Chi Minh'),
('Le Van Cuong', 'cuong@email.com', '0903333333', 'Da Nang'),
('Pham Thi Dung', 'dung@email.com', '0904444444', 'Can Tho'),
('Hoang Van Em', 'em@email.com', '0905555555', 'Hai Phong');

INSERT INTO Products (category_id, product_name, price, stock_qty) VALUES
(1, 'Laptop Dell', 15000000, 20),
(1, 'Tai nghe Sony', 5500000, 50),
(2, 'Ao thun Uniqlo', 350000, 200),
(3, 'Sach Clean Code', 250000, 100),
(4, 'Noi com Sunhouse', 850000, 80);

INSERT INTO Orders (user_id, status, shipping_name, shipping_phone, shipping_address, total_money, order_date) VALUES
(1, 'Paid', 'Nguyen Van An', '0901111111', 'Ha Noi', 20500000, '2024-03-01 10:00:00'),
(2, 'Paid', 'Tran Thi Bich', '0902222222', 'Ho Chi Minh', 950000, '2024-03-05 14:00:00'),
(3, 'Paid', 'Le Van Cuong', '0903333333', 'Da Nang', 15000000, '2024-03-10 09:00:00'),
(4, 'Pending', 'Pham Thi Dung', '0904444444', 'Can Tho', 1550000, '2024-03-15 16:00:00'),
(1, 'Cancelled', 'Nguyen Van An', '0901111111', 'Ha Noi', 500000, '2024-03-20 11:00:00');

INSERT INTO Order_Details (order_id, product_id, product_name, unit_price, quantity) VALUES
(1, 1, 'Laptop Dell', 15000000, 1),
(1, 2, 'Tai nghe Sony', 5500000, 1),
(2, 3, 'Ao thun Uniqlo', 350000, 2),
(2, 4, 'Sach Clean Code', 250000, 1),
(3, 1, 'Laptop Dell', 15000000, 1),
(4, 5, 'Noi com Sunhouse', 850000, 1),
(4, 3, 'Ao thun Uniqlo', 350000, 2),
(5, 4, 'Sach Clean Code', 250000, 2);


-- D3. TRUY VAN

-- Q1
SELECT o.order_id, o.order_date, u.full_name, o.total_money
FROM Orders o
JOIN Users u ON o.user_id = u.user_id;

-- Q2
SELECT p.*
FROM Products p
JOIN Categories c ON p.category_id = c.category_id
WHERE c.category_name = 'Electronics';

-- Q3
SELECT user_id, full_name, email FROM Users;

-- Q4
SELECT SUM(total_money) AS tong_tien FROM Orders;

-- Q5
SELECT product_id, product_name, SUM(quantity) AS total_quantity
FROM Order_Details
GROUP BY product_id, product_name;

-- Q6
SELECT product_id, product_name, SUM(quantity) AS total_quantity
FROM Order_Details
GROUP BY product_id, product_name
ORDER BY total_quantity DESC
LIMIT 1;

-- Q7
SELECT o.order_id, u.full_name, o.total_money, SUM(od.quantity) AS so_luong_sp
FROM Orders o
JOIN Users u ON o.user_id = u.user_id
JOIN Order_Details od ON o.order_id = od.order_id
GROUP BY o.order_id, u.full_name, o.total_money;

-- Q8
SELECT product_id, product_name FROM Products
WHERE product_id NOT IN (SELECT DISTINCT product_id FROM Order_Details);

-- Q9
SELECT u.user_id, u.full_name, COUNT(o.order_id) AS so_don_hang
FROM Users u
JOIN Orders o ON u.user_id = o.user_id
GROUP BY u.user_id, u.full_name;

-- Q10
SELECT product_id, product_name, price FROM Products
WHERE price > (SELECT AVG(price) FROM Products);

-- Q11
SELECT u.user_id, u.full_name, SUM(o.total_money) AS tong_chi_tieu
FROM Users u
JOIN Orders o ON u.user_id = o.user_id
GROUP BY u.user_id, u.full_name
HAVING tong_chi_tieu > (
    SELECT AVG(tong) FROM (
        SELECT SUM(total_money) AS tong FROM Orders GROUP BY user_id
    ) AS sub
);

-- Q12
SELECT o.order_id, u.full_name, o.total_money
FROM Orders o
JOIN Users u ON o.user_id = u.user_id
WHERE o.total_money = (SELECT MAX(total_money) FROM Orders);

-- Q13
SELECT c.category_id, c.category_name, SUM(od.subtotal) AS tong_doanh_thu
FROM Order_Details od
JOIN Products p ON od.product_id = p.product_id
JOIN Categories c ON p.category_id = c.category_id
GROUP BY c.category_id, c.category_name
ORDER BY tong_doanh_thu DESC
LIMIT 1;

-- Q14
SELECT product_id, product_name, SUM(quantity) AS total_quantity
FROM Order_Details
GROUP BY product_id, product_name
ORDER BY total_quantity DESC, product_id ASC
LIMIT 3;

-- Q15
SELECT user_id, full_name, email FROM Users
WHERE user_id NOT IN (SELECT DISTINCT user_id FROM Orders);