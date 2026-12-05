# Operations-SLA-Analytics
# Customer Support Tickets Analysis (SQL + Power BI)

An end-to-end analysis of 4,000 customer support tickets from a software company. I used **MySQL** to validate and analyze the data, and **Power BI** to build an operations dashboard on response time, resolution time, customer satisfaction, and backlog.

> Completed as part of a data analytics internship project.

---

## Business Problem

A software company has a support team that handles customer issues through tickets. The questions I wanted to answer:

1. How quickly does the support team respond to customers?
2. How effectively does the team resolve issues?
3. How satisfied are customers, and does this differ by channel?
4. Where is the workload and the backlog concentrated?

---

## Dataset

- **Source:** Kaggle (support tickets dataset) — add link here
- **Size:** 4,000 tickets
- **Table:** `support_tickets` in MySQL database `support_db`

| Column | Description |
|---|---|
| ticket_id | Unique ticket identifier |
| opened_at | Date the ticket was opened |
| first_response_min | Minutes until the first response |
| resolved_at | Date the ticket was resolved (NULL if still open) |
| reopened | Whether the ticket was reopened |
| csat | Customer satisfaction score (NULL if no survey response) |
| channel | Email, Chat, In-App, Phone |
| queue | Technical, Billing, Account, Onboarding, Integrations |
| priority | Urgent, High, Normal, Low |
| subject | Ticket subject |
| ticket_status | Open or Resolved |
| survey_status | Survey completion status |
| first_response_logged | Whether a first response was logged |
| resolution_days | Days taken to resolve |
| ticket_time | Time of day the ticket was opened |

---

## Tools Used

- **Excel** — initial data cleaning (checking missing values and formatting the data)
- **MySQL** — data loading, validation, and analysis
- **Power BI** — dashboard and visuals
- **DAX** — KPI measures

---

## Approach

### 1. Data cleaning in Excel
- Reviewed the raw file in Excel to identify missing values.
- Formatted the data (dates, numbers, and text) so it could be loaded cleanly into MySQL.

### 2. Data loading and validation
- Loaded the CSV with `LOAD DATA LOCAL INFILE`, converting blank values to `NULL`.
- Confirmed 4,000 rows and 4,000 unique ticket IDs, so there are **no duplicates**.
- Checked for negative response times (none) and tickets resolved before they were opened.

### 3. Missing values
| Column | Missing | Explanation |
|---|---|---|
| first_response_min | 149 | Kept the rows and excluded the NULLs from response-time averages |
| resolved_at | 225 | Matches exactly the 225 **Open** tickets, so these are not errors |
| csat | 2,774 | Customers who did not answer the survey (about 69%) |

I did not delete these rows, because they still hold useful information such as channel, queue, and priority. SQL aggregate functions like `AVG` ignore NULLs automatically.

### 4. Analysis
- Ticket volume by channel, queue, priority, month, and subject
- Average CSAT and survey responses by channel
- First response and resolution time by channel and priority
- Reopened-ticket rate by queue
- Priority-based response benchmarks (see below)
- Open ticket (backlog) analysis by queue, channel, priority, and month

### 5. Response benchmark
The dataset has no official SLA targets, so I used the **average first response time for each priority** as an internal benchmark, then counted the tickets that exceeded it.

| Priority | Benchmark (minutes) |
|---|---|
| Urgent | 2.79 |
| High | 16.98 |
| Normal | 48.34 |
| Low | 97.26 |

---

## Key Findings

**Headline KPIs**
- Total tickets: **4,000**
- Average first response: **154.64 minutes**
- Average resolution time: **58.96 hours**
- Average CSAT: **3.99 / 5**
- Reopened tickets: **285**
- Open tickets: **225 (5.63%)**

**Volume and workload**
- **Email** is the highest-volume channel (1,368 tickets); **Phone** is the lowest (489).
- **Technical** is the busiest queue (1,282 tickets), followed by Billing (960).
- Normal priority makes up the largest share of tickets (1,935); Urgent is the smallest (298).

**Customer satisfaction**
- **Chat** has the highest CSAT (4.06) and **In-App** the lowest (3.89), but the gap is small (about 0.17 points).
- **In-App** also has the slowest average first response (about 166 minutes).

**Resolution time by priority (dashboard)**
- Low: 109 hours, Normal: 60, High: 26, Urgent: 9 — urgent tickets are resolved fastest, as expected.

**Quality**
- **Billing** has the highest reopened rate (8.65%); other queues range from about 6.5% to 6.9%.

**Backlog**
- **Technical** holds 104 of the 225 open tickets, and **Integrations** has the highest open rate (about 8.8% of its tickets).
- 14 **Urgent** tickets are still open and should be handled first.

**Top ticket subjects** are close in volume (58–60 tickets each) and mostly technical: API rate limits, webhook delivery failures, data export errors, and slow dashboard loading.

---

## Dashboard

The Power BI report has two pages.

**1. Operations SLA Analysis** — KPI cards, monthly ticket volume, volume and CSAT by channel, first response by queue, resolution hours by priority, and ticket volume by priority.

**2. SLA & Backlog Analysis** — open tickets, open ticket rate, and open tickets by month, queue, channel, and priority.

Both pages have slicers for Priority, Channel, Queue, and Opened date.



## Recommendations

1. **Add capacity to the Technical queue.** It has the highest volume and the largest share of the backlog.
2. **Review the Billing process.** It has the highest reopened rate, which suggests issues are not always fully resolved the first time.
3. **Improve In-App support.** It has the slowest response and the lowest CSAT.
4. **Create help articles** for the most common subjects, such as API rate limits and webhook failures, to reduce repeat tickets.
5. **Clear urgent open tickets first.** 14 urgent tickets remain open.
6. **Increase survey response rates.** Only about 31% of tickets have a CSAT score.

---

## Limitations

- **CSAT coverage is low.** Only about 31% of tickets have a score, so the average may not represent all customers, and channel differences are small.
- **No official SLA targets** were available, so the benchmarks are internal averages. Averages can be pulled up by a few very slow tickets, so testing the median is a good next step.
- **Dates have no time component** (`DATE` columns), so resolution time is measured in whole days.
- **Backlog age** should be measured from the latest date in the data, not today's date, because the dataset is historical.
- **January has an unusually high ticket count** (651 compared with 255–333 in other months). I have not yet investigated the cause.



## About Me

**Zubair** — Business Economics graduate and aspiring data analyst.

- LinkedIn: add link here 
- GitHub: add link here
- Email: add email here  zubair113535@gmail.com
