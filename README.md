# 🚚 Smart Delivery Operation Analytics Using PostgreSQL

## 📌 Project Overview

The **Smart Delivery Operation Analytics** project focuses on analyzing food delivery operations using PostgreSQL and SQL.

The project explores customer behavior, restaurant performance, delivery partner efficiency, order cancellations, delivery delays, revenue trends, and customer satisfaction.

The main objective is to transform raw operational data into meaningful business insights that can help improve delivery performance, customer experience, and business decisions.

## 🎯 Project Objectives

- Analyze overall delivery performance and delivery times.
- Identify restaurants associated with longer delivery times.
- Evaluate delivery partner performance.
- Understand order cancellation patterns.
- Analyze revenue trends across restaurants and cities.
- Identify customer purchasing behavior and churn risk.
- Evaluate customer ratings and satisfaction.

## 🗄️ Database Design

Created a relational database using PostgreSQL with seven tables:

| Table | Description |
|---|---|
| customers | Customer details and registration information |
| restaurants | Restaurant information, cuisine, city, and ratings |
| delivery_partners | Delivery partner details and vehicle types |
| orders | Order details, delivery times, amounts, and status |
| payments | Payment methods and transaction amounts |
| ratings | Customer ratings and feedback |
| customer_behavior | Customer spending, order frequency, and churn information |

## 🛠️ Technologies Used

- PostgreSQL
- SQL
- SQL Joins
- Common Table Expressions (CTEs)
- Subqueries
- Aggregate Functions
- Window Functions
- CASE Statements
- Date and Time Functions
- Data Cleaning and Data Analysis

## 🧹 Data Cleaning and Preparation

Performed data quality checks and preparation using SQL:

- Identified potential duplicate records across tables.
- Used `TRIM()` to remove unwanted spaces from text fields.
- Checked data consistency using constraints.
- Handled missing delivery timestamps using a sentinel date in the dataset.
- Filtered sentinel timestamps from delivery-time calculations.

## 📊 Business Questions and Analysis

### 1. Delivery Performance Analysis

- Which restaurants have the longest average delivery times?
- Which delivery partners have the highest average delivery times?
- Which cities experience the most delivery delays?
- Are delivery times increasing or decreasing over time?
- Which are the fastest delivery partners?

### 2. Order Cancellation Analysis

- Which restaurants have the highest number of cancellations?
- Which cities have the highest cancellation rates?
- On which days and hours do cancellations peak?
- What is the monthly cancellation trend?
- How much potential revenue is associated with cancelled orders?

### 3. Revenue Analysis

- Which restaurants generate the highest revenue?
- Which cities contribute the most to overall revenue?
- Which payment methods are most popular?
- What are the monthly revenue trends?
- Which cuisine types generate the highest revenue?

### 4. Customer Behavior Analysis

- Who are the top 10 customers based on lifetime spending?
- Which customers order most frequently?
- Which customers have been inactive for more than 90 days?
- What behavioral patterns indicate customer churn risk?
- Which high-spending customers are at risk of churn?
- How does customer churn vary by city?

### 5. Delivery Partner Performance

- Which partners complete the highest number of successful deliveries?
- Which partners have the most cancellations?
- What is the average customer rating per delivery partner?
- Which partners receive low ratings despite fast delivery?
- How do delivery partners rank based on delivery time?

### 6. Customer Satisfaction Analysis

- How do delivery times relate to customer ratings?
- Which delivery speed categories receive better ratings?
- Which delivery partners have higher customer satisfaction?

## 📈 Key SQL Concepts Practiced

| SQL Concept | Application |
|---|---|
| Joins | Combining customer, order, restaurant, and partner data |
| GROUP BY | Summarizing business metrics |
| HAVING | Filtering aggregated results |
| CTEs | Organizing complex analytical queries |
| Subqueries | Identifying high-value and inactive customers |
| CASE WHEN | Customer segmentation and delivery categorization |
| Window Functions | Ranking and month-over-month comparisons |
| LAG() | Comparing current and previous month metrics |
| EXTRACT() | Calculating delivery duration |
| DATE_TRUNC() | Monthly revenue and cancellation trends |

## 💡 Business Value

This analysis can help food delivery businesses:

- Identify operational bottlenecks.
- Improve delivery partner efficiency.
- Reduce order cancellations.
- Understand customer purchasing patterns.
- Identify customers at risk of leaving.
- Monitor revenue performance.
- Improve customer satisfaction.

## 📂 Project Repository

This repository contains the SQL scripts used for database creation, data cleaning, and business analysis.

## 👨‍💻 Author

**Vinay Madha**

B.Tech – Data Science

- GitHub: [Chintu8247](https://github.com/Chintu8247)
- LinkedIn: [Vinay Madha](https://www.linkedin.com/in/vinay-madha-66b414318)

---

⭐ If you find this project useful, feel free to explore the SQL queries and analysis.

**Keep Learning | Keep Building | Keep Growing**
