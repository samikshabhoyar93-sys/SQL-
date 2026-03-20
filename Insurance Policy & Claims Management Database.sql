CREATE DATABASE insurance_project;
USE insurance_project;
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    name VARCHAR(100),
    date_of_birth DATE,
    phone VARCHAR(15)
); 

INSERT INTO customers VALUES
(1, 'Rahul Sharma', '1990-05-10', '9876543210'),
(2, 'Priya Verma', '1988-09-21', '9876501234'),
(3, 'Amit Patil', '1995-02-15', '9876512345'),
(4, 'Sneha Kulkarni', '1992-11-30', '9876598765');

SELECT * FROM customers; 

CREATE TABLE agents (
    agent_id INT PRIMARY KEY,
    name VARCHAR(100),
    department VARCHAR(100)
);

INSERT INTO agents VALUES
(1, 'Rohit Mehta', 'Auto Insurance'),
(2, 'Anjali Singh', 'Home Insurance'),
(3, 'Vikas Deshmukh', 'Life Insurance'); 

select * from customers; 
CREATE TABLE policies (
    policy_id INT PRIMARY KEY,
    customer_id INT,
    agent_id INT,
    policy_type VARCHAR(50),
    premium DECIMAL(10,2),
    start_date DATE,
    end_date DATE,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (agent_id) REFERENCES agents(agent_id)
); 

INSERT INTO policies VALUES
(101, 1, 1, 'Auto', 12000, '2024-01-01', '2027-01-01'),
(102, 2, 2, 'Home', 15000, '2023-06-01', '2026-06-01'),
(103, 1, 3, 'Life', 20000, '2022-03-01', '2032-03-01'),
(104, 3, 1, 'Auto', 10000, '2024-05-01', '2027-05-01'),
(105, 4, 2, 'Home', 18000, '2024-07-01', '2027-07-01'); 

select * from policies; 

CREATE TABLE claims (
    claim_id INT PRIMARY KEY,
    policy_id INT,
    claim_date DATE,
    description VARCHAR(255),
    claim_amount DECIMAL(10,2),
    status VARCHAR(20),
    FOREIGN KEY (policy_id) REFERENCES policies(policy_id)
); 

INSERT INTO claims VALUES
(201, 101, '2025-01-10', 'Car accident damage', 50000, 'Approved'),
(202, 102, '2025-02-15', 'House repair', 30000, 'Pending'),
(203, 103, '2025-03-20', 'Medical emergency', 70000, 'Approved'),
(204, 101, '2025-04-01', 'Minor accident', 15000, 'Rejected'),
(205, 104, '2025-05-12', 'Vehicle theft', 60000, 'Pending'); 

select * from claims; 

CREATE TABLE payments (
    payment_id INT PRIMARY KEY,
    claim_id INT,
    payment_date DATE,
    amount DECIMAL(10,2),
    FOREIGN KEY (claim_id) REFERENCES claims(claim_id)
);

INSERT INTO payments VALUES
(301, 201, '2025-01-20', 50000),
(302, 203, '2025-03-30', 70000);

select * from payments; 

-- 1) List all claims for a specific customer.
SELECT c.claim_id, cu.name AS customer_name, c.claim_date, c.claim_amount, c.status
FROM claims c
JOIN policies p ON c.policy_id = p.policy_id
JOIN customers cu ON p.customer_id = cu.customer_id
WHERE cu.name = 'Customer Name'; 

-- 2) Calculate the total claim amount paid out per policy type.
SELECT p.policy_type, SUM(c.claim_amount) AS total_claim_amount
FROM claims c
JOIN policies p ON c.policy_id = p.policy_id
WHERE c.status = 'Approved'
GROUP BY p.policy_type; 

-- 3) Find the agent who has sold the most policies.
SELECT a.agent_id, a.name, COUNT(p.policy_id) AS total_policies
FROM agents a
JOIN policies p ON a.agent_id = p.agent_id
GROUP BY a.agent_id, a.name
ORDER BY total_policies DESC
LIMIT 1; 

-- 4) Identify customers with more than one active policy.
SELECT cu.customer_id, cu.name, COUNT(p.policy_id) AS active_policies
FROM customers cu
JOIN policies p ON cu.customer_id = p.customer_id
WHERE CURRENT_DATE BETWEEN p.start_date AND p.end_date
GROUP BY cu.customer_id, cu.name
HAVING COUNT(p.policy_id) > 1; 

-- 5) Calculate the average claim amount. 
SELECT AVG(claim_amount) AS average_claim_amount
FROM claims; 

-- 6) Find policies that have no claims filed against them. 
SELECT p.policy_id, p.policy_type
FROM policies p
LEFT JOIN claims c ON p.policy_id = c.policy_id
WHERE c.claim_id IS NULL; 

-- 7) List all claims that are still pending approval.
SELECT *
FROM claims
WHERE status = 'Pending'; 

-- 8) Calculate the total premium revenue per agent.
SELECT a.agent_id, a.name, SUM(p.premium) AS total_revenue
FROM agents a
JOIN policies p ON a.agent_id = p.agent_id
GROUP BY a.agent_id, a.name; 

-- 9) Identify the most common type of claim. 
SELECT p.policy_type, COUNT(c.claim_id) AS total_claims
FROM claims c
JOIN policies p ON c.policy_id = p.policy_id
GROUP BY p.policy_type
ORDER BY total_claims DESC
LIMIT 1; 

-- 10) Find the customer with the highest total claim amount approved.
SELECT cu.customer_id, cu.name, SUM(c.claim_amount) AS total_claim
FROM customers cu
JOIN policies p ON cu.customer_id = p.customer_id
JOIN claims c ON p.policy_id = c.policy_id
WHERE c.status = 'Approved'
GROUP BY cu.customer_id, cu.name
ORDER BY total_claim DESC
LIMIT 1;