🛒 OLIST E-Commerce SQL Analysis

This project analyzes an E-Commerce dataset using SQL queries. The goal is to extract meaningful business insights such as revenue trends, top-performing products, and seller performance.

📂 Dataset Information

The dataset contains multiple interconnected tables that capture the entire e-commerce workflow:

customers – customer information (location, unique IDs).

orders – order-level details (status, timestamps, delivery dates).

order_items – items within each order (product, seller, price, freight).

products – product catalog (category, weight, dimensions).

sellers – seller details (location).

order_payments – payment details (method, installments, value).

order_reviews – customer feedback and review scores.

geolocation – mapping between ZIP codes and geographical coordinates.

product_category_name_translation – translations of category names.

leads_qualified & leads_closed – marketing and sales funnel information.

🗂️ Database Schema

Below is the Entity Relationship Diagram (ERD) of the dataset:

This schema shows how different tables (orders, customers, sellers, products, etc.) are linked together through primary keys and foreign keys.

<img width="882" height="611" alt="image" src="https://github.com/user-attachments/assets/40053e08-d4a7-45a4-9ac5-5ac384ced2f3" />

🔍 SQL Queries Implemented
1. Customer Insights

Total customers and repeat buyers.

Customer distribution by state.

Average number of items per order.

2. Product & Sales Insights

Top 10 product categories by revenue (using DENSE_RANK).

Seller revenue analysis (using CTE).

Average basket size (items per order).

3. Delivery Insights

Percentage of late deliveries.

Average delivery time per state.

Sellers ranked by on-time delivery performance.

4. Payment Insights

Most common payment methods.

Installment trends and correlation with order value.

Payment behavior by state.

5. Customer Feedback

Average review score overall.

Review scores by category, state, and seller.

Relationship between late delivery and review scores.

🚀 How to Run

Import the dataset into your SQL database (SQLite).

Open your SQL editor (VSCode SQL extension).

Copy any query from the project folder.

Run queries and analyze results.

📈 Insights You Can Derive

Best-selling products and high-revenue categories.

Top-performing sellers by revenue and delivery performance.

Customer loyalty trends (repeat buyers).

Payment behaviors across regions.

Impact of delivery performance on customer reviews.

🛠️ Tech Stack

SQL (PostgreSQL / SQLite / MySQL)

Tools: VS Code (SQL extension), DBeaver, or PgAdmin

Dataset: Brazilian E-Commerce Public Dataset
"https://www.kaggle.com/datasets/terencicp/e-commerce-dataset-by-olist-as-an-sqlite-database/data"

✨ This project provides a complete SQL-driven business analysis, helping decision-makers optimize product strategy, logistics, and customer experience.
