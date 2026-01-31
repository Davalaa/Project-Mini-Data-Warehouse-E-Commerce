truncate table stg_users;
truncate table stg_orders;
truncate table stg_order_status;

insert into stg_users (user_id, email, created_at, updated_at) values
(1, 'oldmail1@example.com', '2023-12-20 09:00:00', '2024-01-02 08:00:00'),
(1, 'newmail1@example.com', '2023-12-20 09:00:00', '2024-01-03 12:00:00'),
(2, 'user2@example.com',    '2023-12-25 10:00:00', '2024-01-01 10:00:00'),
(3, 'user3@example.com',    '2023-12-28 14:00:00', '2024-01-04 11:00:00');

insert into stg_orders (order_id, user_id, event_ts, amount) values
(101, 1, '2024-01-03 13:00:00', 120.50),
(102, 2, '2024-01-02 09:30:00',  50.00),
(103, 3, '2024-01-04 12:15:00',  75.25),
(104, 1, '2024-01-05 18:40:00', 200.00);

insert into stg_order_status (order_id, status, updated_at) values
(101, 'PAID',    '2024-01-03 13:05:00'),
(102, 'CREATED', '2024-01-02 09:31:00'),
(103, 'PAID',    '2024-01-04 12:20:00'),
(104, 'CREATED', '2024-01-05 18:41:00');
