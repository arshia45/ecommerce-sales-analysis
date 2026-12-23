# E-Commerce Sales & Customer Analytics

## Project Overview
This project focuses on analysing e-commerce sales and customer data using **SQL and Power BI** to understand business performance, customer purchasing behaviour, revenue contribution, customer segmentation and churn.

The project combines customer, transaction and product information to generate meaningful business insights through SQL analysis and interactive Power BI dashboards.

## Project Objectives

- **Customer Purchasing Behaviour:** Analyse customer purchase frequency, spending patterns and identify high-revenue customers.
- **Customer Segmentation:** Categorize customers into High-Value, Medium-Value and Low-Value groups based on purchasing value.
- **RFM Analysis:** Apply Recency, Frequency and Monetary analysis to understand customer behaviour and identify valuable customer segments.
- **Customer Churn Analysis:** Identify Active, At-Risk and Churned customers based on their last purchase date.

## Tools & Technologies

| Tool | Purpose |
|---|---|
| SQL (MySQL) | Data querying, data quality checks, table merging and exploratory data analysis |
| Power BI | Data visualization, interactive dashboards and KPI reporting |
| Power Query Editor | Data cleaning and transformation |
| DAX | Calculated measures and business metrics |

## Dataset Description

- **Total Records:** 31,429
- **Data Type:** E-commerce customer, transaction and product data.
- **Key Fields:** Customer ID, Transaction ID, Transaction Date, Product ID, Quantity, Transaction Price, Discount, Category, Cost, Product Price, Gross Amount and Net Amount.

A calculated Net Amount column was created for revenue analysis.

## Project Workflow

1. **Database Setup:** Created and prepared the database for analysis.
2. **Data Quality Checks:** Reviewed missing values, null values, duplicates, data types and field consistency.
3. **Table Merging:** Combined relevant customer, transaction and product information.
4. **Exploratory Data Analysis (EDA):** Analysed sales trends, customer purchasing patterns and revenue contribution.
5. **Business Analysis:** Performed customer segmentation, RFM analysis and churn analysis.
6. **Dashboard Development:** Created interactive Power BI dashboards using DAX measures and Power Query Editor.

## Power BI Dashboard

### 1. Business Overview
Provides an overview of overall business performance.

**Key KPIs:**
- Total Revenue: 436.81M
- Total Profit: 101.74M
- Total Transactions: 24.432K
- Genuine Customers: 1,002

**Visualizations:**
- Top 5 Customers
- Total Customers by Location
- Revenue Contribution by Category
- Quantity Sold by Category

### 2. Customer Analysis
Focuses on customer purchasing behaviour, spending patterns and RFM segmentation.

**Key KPIs:**
- Repeat Customers: 901
- Average Revenue per Customer: 54.60K
- Average Purchase Frequency: 24.38
- One-Time Customers: 101

**Visualizations:**
- Customer Distribution by RFM Segment
- Customer Spending Behaviour
- Revenue Contribution by RFM Segment

### 3. Churn Analysis
Monitors customer inactivity and identifies customers at risk of leaving.

**Key KPIs:**
- Churned Customers: 148
- At-Risk Customers: 57
- Customer Churn Rate: 1.85%
- Revenue at Risk: 15.30M

**Visualizations:**
- Churn Trend Over Time
- Churn by Acquisition Channel
- Churned Customers by Location
- Customer Inactivity Distribution

**Customer Status Classification:**

| Customer Status | Definition |
|---|---|
| Active | Purchased within the last 60 days |
| At Risk | No purchase for 60–90 days |
| Churned | No purchase for more than 90 days |

## Key Business Insights

- **Category Contribution:** Electronics contributes the highest revenue at 66.37%, followed by Home (14.3%), Clothing (8.27%), Sports (7.87%) and Beauty (3.13%).
- **Customer Spending Behaviour:** 516 New Customers, 244 Regular Customers and 242 VIP Customers.
- **RFM Analysis:** Hibernating is the largest customer segment with 264 customers, followed by Champions with 224 customers.
- **Revenue by RFM Segment:** Champions contribute the highest revenue of 222.52M, followed by Loyal Customers (72.72M).
- **Churn by Acquisition Channel:** Ads account for 60 churned customers, Organic for 56 and Referral for 32.
- **Churn by Location:** Jaipur and Mumbai have the highest displayed churn count, with 18 customers each.
- **Customer Inactivity:** 797 Active, 57 At-Risk and 148 Churned customers.

## Conclusion

This project demonstrates the practical application of SQL and Power BI in analysing e-commerce data and generating business-focused insights.

It helped develop practical skills in SQL querying, data cleaning, exploratory data analysis, customer segmentation, RFM analysis, churn analysis, DAX calculations and interactive dashboard development.

The analysis provides a better understanding of business performance and customer behaviour, helping identify valuable customer segments and areas requiring further investigation.

---

**Project:** E-Commerce Sales & Customer Analytics  
**Tools:** MySQL | Power BI | Power Query | DAX
