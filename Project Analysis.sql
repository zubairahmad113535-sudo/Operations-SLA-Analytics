CREATE DATABASE IF NOT EXISTS support_db;
USE support_db;

CREATE TABLE support_tickets (
    ticket_id             VARCHAR(10),
    opened_at             DATE,
    first_response_min    INT,
    resolved_at           DATE NULL,
    reopened              BOOLEAN,
    csat                  TINYINT NULL,
    channel               VARCHAR(20),
    queue                 VARCHAR(30),
    priority              VARCHAR(20),
    subject               VARCHAR(150),
    ticket_status         VARCHAR(20),
    survey_status         VARCHAR(20),
    first_response_logged VARCHAR(5),
    resolution_days       INT NULL,
    ticket_time           TIME NULL
);

SET GLOBAL local_infile = 1;

LOAD DATA LOCAL INFILE 'C:/Users/zubai/OneDrive/Desktop/Arrowstock 2/support-tickets_sql.csv'
INTO TABLE support_tickets
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(ticket_id, opened_at, first_response_min, @resolved_at, @reopened, @csat,
 channel, queue, priority, subject, ticket_status, survey_status,
 first_response_logged, @res_days, @time, @dummy)
SET resolved_at     = NULLIF(@resolved_at, ''),
    reopened        = (@reopened = 'TRUE'),
    csat            = NULLIF(@csat, ''),
    resolution_days = NULLIF(@res_days, ''),
    ticket_time     = IF(@time = '', NULL, STR_TO_DATE(@time, '%h:%i:%s %p'));
    
    ---  Display all records.
    select * from support_tickets ;
    
    --- Count the total number of tickets.
    select count(*) from support_tickets;
   ---  4000
   
 ---   Find the total number of unique tickets
 select count(distinct(ticket_id)) as unique_id from support_tickets;
 --- 4000
---  Check duplicate ticket IDs.
select ticket_id as Duplicat_record from support_tickets group by ticket_id having count(*) >1;
--- 0
--- Count missing first-response values.
SELECT COUNT(*) AS missing_first_response
FROM  support_tickets
WHERE first_response_min IS NULL;
--- 149

--- Count missing resolution dates.
SELECT COUNT(*) AS missing_resolution_dates
FROM support_tickets
WHERE resolved_at IS NULL;
--- 225

-- Check negative first-response values.
SELECT *
FROM support_tickets
WHERE first_response_min < 0;
-- 0

--- Count tickets by ticket status.
SELECT
    Ticket_Status,
    COUNT(*) AS total_tickets
FROM support_tickets
GROUP BY Ticket_Status;
select * from support_tickets;

--- Count missing values across important columns.
SELECT
    SUM(first_response_min IS NULL) AS missing_response,
    SUM(resolved_at IS NULL) AS missing_resolution,
    SUM(csat IS NULL) AS missing_csat
FROM support_tickets;
--- 149	225	2774


---  Count tickets by channel.
SELECT
    channel,
    COUNT(*) AS total_tickets
FROM support_tickets
GROUP BY channel
ORDER BY total_tickets DESC;
--- Email	1368
--- Chat	1191
--- In-App	952
--- Phone	489


--- Count tickets by queue.
SELECT
    queue,
    COUNT(*) AS total_tickets
FROM support_tickets
GROUP BY queue
ORDER BY total_tickets DESC;
--- Technical	1282
--- Billing	960
---  Account	647
--- Onboarding	586
--- Integrations	525


---  Count tickets by priority.
SELECT
    priority,
    COUNT(*) AS total_tickets
FROM  support_tickets
GROUP BY priority
ORDER BY total_tickets DESC;
--- Normal	1935
--- High	903
--- Low	864
--- Urgent	298

--- Average CSAT and survey response counts by channel
SELECT
    channel,
    COUNT(*) AS total_tickets,
    COUNT(csat) AS survey_responses,
    ROUND(AVG(csat), 2) AS average_csat
FROM support_tickets
GROUP BY channel
ORDER BY average_csat DESC;

--- Chat	1191	353	4.06
--- Phone	489	155	4.03
--- Email	1368	408	3.98
--- In-App	952	310	3.89

--- Compare ticket status with missing resolution dates
SELECT
    ticket_status,
    COUNT(*) AS total_tickets,
    SUM(resolved_at IS NULL) AS missing_resolution_dates,
    SUM(resolved_at IS NOT NULL) AS recorded_resolution_dates
FROM support_tickets
GROUP BY ticket_status;
--- Resolved	3775	0	3775
--- Open	225	225	0



 --- Find the highest-volume channel.
SELECT
    channel,
    COUNT(*) AS total_tickets
FROM support_tickets
GROUP BY channel
ORDER BY total_tickets DESC
LIMIT 1;
--- Email	1368


---  Find the highest-workload queue.
SELECT
    queue,
    COUNT(*) AS total_tickets
FROM support_tickets
GROUP BY queue
ORDER BY total_tickets DESC
LIMIT 1;
--- Technical	1282


---  Calculate monthly ticket volume.
SELECT
    YEAR(opened_at) AS ticket_year,
    MONTH(opened_at) AS ticket_month,
    COUNT(*) AS total_tickets
FROM support_tickets
GROUP BY
    YEAR(opened_at),
    MONTH(opened_at)
ORDER BY ticket_year, ticket_month;


--- Find the top five subjects by ticket volume.
SELECT
    subject,
    COUNT(*) AS total_tickets
FROM support_tickets
GROUP BY subject
ORDER BY total_tickets DESC
LIMIT 5;
--- Question About The Api Rate Limit	60
--- Request To The Api Rate Limit	59
--- Request To Webhook Deliveries Failing	58
--- Error When Export My Data	58
--- Issue With The Dashboard Loading Slowly	58


---  Compare ticket volume by channel and priority.
SELECT
    channel,
    priority,
    COUNT(*) AS total_tickets
FROM support_tickets
GROUP BY channel, priority
ORDER BY channel, total_tickets DESC;

--- Check tickets resolved before they were opened.
select * from support_tickets WHERE resolved_at < opened_at; ;

--- Find the most common ticket subjects by priority.
SELECT
    priority,
    subject,
    COUNT(*) AS total_tickets
FROM support_tickets
GROUP BY priority, subject
ORDER BY priority, total_tickets DESC;

