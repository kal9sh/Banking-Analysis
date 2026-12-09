create database if not exists banking_analysis;
use banking_analysis;

create table customers (
    customer_id   int primary key,
    customer_name varchar(50),
    city          varchar(50)
);

create table branches (
    branch_id   int primary key,
    branch_name varchar(100)
);

create table accounts (
    account_id   int primary key,
    customer_id  int,
    branch_id    int,
    account_type varchar(20),
    opened_date  date,
    foreign key (customer_id) references customers(customer_id),
    foreign key (branch_id)   references branches(branch_id)
);

create table loans (
    loan_id     int primary key,
    customer_id int,
    loan_type   varchar(30),
    loan_amount decimal(12,2),
    loan_status varchar(20),
    foreign key (customer_id) references customers(customer_id)
);

create table transactions (
    transaction_id int primary key,
    account_id     int,
    txn_type       varchar(20),
    amount         decimal(12,2),
    txn_time       datetime,
    foreign key (account_id) references accounts(account_id)
);


insert into customers values
(1, 'Amit',  'Mumbai'),
(2, 'Priya', 'Pune'),
(3, 'Rahul', 'Delhi'),
(4, 'Sneha', 'Mumbai'),
(5, 'Karan', 'Delhi');

insert into branches values
(1, 'Mumbai Central'),
(2, 'Pune Camp'),
(3, 'Delhi South');

insert into accounts values
(101, 1, 1, 'Savings', '2023-01-10'),
(102, 2, 2, 'Savings', '2023-03-15'),
(103, 3, 3, 'Current', '2023-05-20'),
(104, 4, 1, 'Savings', '2024-02-01'),
(105, 5, 3, 'Savings', '2024-06-12');

insert into loans values
(1, 1, 'Home',      2500000, 'Active'),
(2, 3, 'Business',   800000, 'Defaulted'),
(3, 4, 'Car',        600000, 'Active'),
(4, 5, 'Personal',   150000, 'Closed');

insert into transactions values
(1,  101, 'Deposit',    50000, '2025-01-01 10:00:00'),
(2,  101, 'Withdrawal',  5000, '2025-01-02 11:00:00'),
(3,  101, 'Withdrawal',  3000, '2025-01-02 17:00:00'),
(4,  101, 'Deposit',    20000, '2025-01-09 10:00:00'),
(5,  102, 'Deposit',    40000, '2025-01-03 10:00:00'),
(6,  102, 'Withdrawal', 10000, '2025-01-05 12:00:00'),
(7,  102, 'Deposit',    15000, '2025-01-10 09:00:00'),
(8,  103, 'Deposit',    90000, '2025-01-04 10:00:00'),
(9,  103, 'Withdrawal', 60000, '2025-01-06 14:00:00'),
(10, 103, 'Withdrawal', 20000, '2025-01-12 15:00:00'),
(11, 104, 'Deposit',    30000, '2025-01-07 10:00:00'),
(12, 104, 'Withdrawal',  8000, '2025-01-08 13:00:00'),
(13, 105, 'Deposit',    12000, '2025-01-08 16:00:00'),
(14, 105, 'Withdrawal',  2000, '2025-01-11 10:00:00'),
(15, 105, 'Withdrawal',  4000, '2025-01-11 18:00:00'),
(16, 101, 'Withdrawal',  7000, '2025-01-13 10:00:00');

select c.customer_name, sum(t.amount) as total_value
from transactions t
join accounts a  on t.account_id = a.account_id
join customers c on a.customer_id = c.customer_id
group by c.customer_id, c.customer_name
order by total_value desc
limit 5;
 
select c.customer_name,
       date(t.txn_time) as txn_date,
       count(*) as withdrawals,
       sum(t.amount) as total_withdrawn
from transactions t
join accounts a  on t.account_id = a.account_id
join customers c on a.customer_id = c.customer_id
where t.txn_type = 'Withdrawal'
group by c.customer_id, c.customer_name, date(t.txn_time)
having count(*) > 1;
 
select account_id,
       count(*) as txn_count,
       rank() over (order by count(*) desc) as account_rank
from transactions
group by account_id
order by account_rank, account_id;
 
select b.branch_name, sum(t.amount) as total_deposits
from transactions t
join accounts a on t.account_id = a.account_id
join branches b on a.branch_id = b.branch_id
where t.txn_type = 'Deposit'
group by b.branch_id, b.branch_name
order by total_deposits desc;
 
select c.customer_name,
       sum(case when t.txn_type = 'Deposit' then t.amount else 0 end) as deposits,
       sum(case when t.txn_type = 'Withdrawal' then t.amount else 0 end) as withdrawals,
       sum(case when t.txn_type = 'Deposit' then t.amount else -t.amount end) as net_flow
from transactions t
join accounts a  on t.account_id = a.account_id
join customers c on a.customer_id = c.customer_id
group by c.customer_id, c.customer_name
order by net_flow desc;
 
with account_value as (
    select b.branch_name, a.account_id,
           sum(t.amount) as total_value,
           rank() over (partition by b.branch_id
                        order by sum(t.amount) desc) as rnk
    from transactions t
    join accounts a on t.account_id = a.account_id
    join branches b on a.branch_id = b.branch_id
    group by b.branch_id, b.branch_name, a.account_id
)
select branch_name, account_id, total_value
from account_value
where rnk = 1
order by total_value desc;
 
select b.branch_name,
       count(distinct a.customer_id) as active_customers,
       count(*) as total_transactions
from transactions t
join accounts a on t.account_id = a.account_id
join branches b on a.branch_id = b.branch_id
group by b.branch_id, b.branch_name
order by active_customers desc, total_transactions desc;
 