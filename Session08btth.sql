CREATE DATABASE session08;
USE session08;

-- Bảng khách hàng
CREATE TABLE customers  (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_name VARCHAR(100) not null,
    email VARCHAR(100) not null unique,
    phone varchar(10) not null unique
);

create table categories(
	category_id  INT PRIMARY KEY AUTO_INCREMENT,
    category_name varchar(255) not null unique
);

create table products (
	product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name varchar(255) not null unique,
    price decimal(10.2) not null check (price > 0),
    category_id int not null
);

create table orders (
	order_id iNT PRIMARY KEY AUTO_INCREMENT,
    customer_id int not null,
    order_date datetime,
    status enum('pending', 'completed', 'cancel') default 'pending'
);

create table order_items (
	order_item_id iNT PRIMARY KEY AUTO_INCREMENT,
    order_id int,
    product_id int,
    quantity int not null check (quantity > 0),
    foreign key (order_id) references orders(order_id),
	foreign key (product_id) references products(product_id)
);

insert into customers (customer_name, email, phone) values
('nguyen van a', 'a@gmail.com', '0900000001'),
('tran thi b', 'b@gmail.com', '0900000002'),
('le van c', 'c@gmail.com', '0900000003');

insert into categories (category_name) values
('dien thoai'),
('laptop'),
('phu kien');

insert into products (product_name, price, category_id) values
('iphone 15', 25000000, 1),
('samsung s24', 22000000, 1),
('macbook pro', 45000000, 2),
('dell xps', 38000000, 2),
('chuot logitech', 500000, 3),
('ban phim co', 1500000, 3),
('airpods', 4500000, 3);

insert into orders (customer_id, order_date, status) values
(1, now(), 'completed'),
(2, now(), 'pending'),
(3, now(), 'completed');

insert into order_items (order_id, product_id, quantity) values
(1, 1, 1),
(1, 5, 2),
(2, 3, 1),
(3, 2, 1),
(3, 7, 1);
-- Lấy danh sách tất cả danh mục sản phẩm trong hệ thống.
select * from categories;
-- Lấy danh sách đơn hàng có trạng thái là COMPLETED
select * from orders
where status = 'completed';
-- Lấy danh sách sản phẩm và sắp xếp theo giá giảm dần
select * from products
order by price desc;
-- Lấy 5 sản phẩm có giá cao nhất, bỏ qua 2 sản phẩm đầu tiên
select * from products
order by price desc
limit 5 offset 2;
-- Lấy danh sách sản phẩm kèm tên danh mục
select p.product_id, p.product_name, p.price, c.category_name
from products p
join categories c on p.category_id = c.category_id;
-- Lấy danh sách đơn hàng gồm: order_id, order_date, customer_name, status
select o.order_id, o.order_date, cu.customer_name, o.status
from orders o
join customers cu on o.customer_id = cu.customer_id;
-- Tính tổng số lượng sản phẩm trong từng đơn hàng
select o.order_id, sum(oi.quantity)
from orders o
join order_items oi on o.order_id = oi.order_id
group by o.order_id;
-- Thống kê số đơn hàng của mỗi khách hàng
select cu.customer_id, cu.customer_name, count(o.order_id)
from customers cu
join orders o on cu.customer_id = o.customer_id
group by cu.customer_id, cu.customer_name;
-- Lấy danh sách khách hàng có tổng số đơn hàng ≥ 2
select cu.customer_id, cu.customer_name, count(o.order_id)
from customers cu
join orders o on cu.customer_id = o.customer_id
group by cu.customer_id, cu.customer_name
having count(o.order_id) >= 2;
-- Thống kê giá trung bình, thấp nhất và cao nhất của sản phẩm theo danh mục
select c.category_name,
       avg(p.price),
       min(p.price),
       max(p.price)
from categories c
join products p on c.category_id = p.category_id
group by c.category_name;
-- Lấy danh sách sản phẩm có giá cao hơn giá trung bình của tất cả sản phẩm
select * from products
where price > (
    select avg(price) from products
);
-- Lấy danh sách khách hàng đã từng đặt ít nhất một đơn hàng
select * from customers
where customer_id in (
    select customer_id from orders
);
-- Lấy đơn hàng có tổng số lượng sản phẩm lớn nhất.
select order_id, sum(quantity) from order_items
group by order_id
having sum(quantity) = (
    select max(total_qty)
    from (
        select sum(quantity) as total_qty
        from order_items
        group by order_id
    ) t
);
-- Lấy tên khách hàng đã mua sản phẩm thuộc danh mục có giá trung bình cao nhất
select distinct customer_name from customers
where customer_id in (
    select o.customer_id from orders o
    join order_items oi on o.order_id = oi.order_id
    join products p on oi.product_id = p.product_id
    where p.category_id = (
        select category_id from products
        group by category_id
        order by avg(price) desc limit 1
    )
);
-- Từ bảng tạm (subquery), thống kê tổng số lượng sản phẩm đã mua của từng khách hàng
-- select c.customer_name, t.total_quantity from customers c
-- 		join ( select o.customer_id, sum(oi.quantity) as total_quantity

--     -- bảng orders: xác định đơn hàng thuộc khách nào
--     from orders o

--     -- bảng order_items: chứa sản phẩm và số lượng trong từng đơn
--     join order_items oi 
--         on o.order_id = oi.order_id

--     -- gom nhóm theo customer_id để tính tổng cho từng khách
--     group by o.customer_id

-- ) t 
-- -- nối bảng customers với bảng tạm thông qua customer_id
-- on c.customer_id = t.customer_id;
