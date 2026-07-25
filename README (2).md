# Target Brazil E-Commerce — SQL Case Study

## Problem Statement

Target is a globally renowned retailer known for its value, innovation, and guest experience. This project analyzes Target's e-commerce operations in Brazil using a dataset of ~100,000 orders placed between 2016 and 2018.

Acting as a data analyst, the goal is to explore the dataset across customer behavior, sales trends, payments, freight, and delivery performance — and translate those findings into actionable business recommendations that could help Target improve its operations in the Brazilian market.

## Dataset

The data is spread across 8 relational CSV tables, loaded into a MySQL database (`olist_ecommerce`):

| Table | Description |
|---|---|
| `customers` | Customer ID, location (city/state/zip) |
| `orders` | Order status, purchase/delivery timestamps, estimated delivery date |
| `order_items` | Line-item level price, freight value, product & seller IDs |
| `payments` | Payment type, installments, payment value |
| `products` | Product category, weight, dimensions |
| `sellers` | Seller ID and location |
| `geolocation` | Lat/long by zip code prefix |
| `reviews` | Review score and comments |

## Scope of Analysis

The project is structured around 7 evaluation areas:

1. **Initial Exploration** — schema check, column data types, order date range, customer geography
2. **In-depth Exploration** — yearly order trends, monthly seasonality, time-of-day ordering behavior
3. **Evolution of E-commerce in Brazil** — month-on-month orders by state, customer distribution across states
4. **Impact on Economy** — order/freight value analysis, 2017 vs 2018 (Jan–Aug) cost growth, state-wise revenue
5. **Sales, Freight & Delivery Performance** — delivery time vs. estimate, top/bottom states by freight cost and delivery speed
6. **Payment Analysis** — payment type trends over time, installment (EMI) distribution
7. **Insights & Recommendations** — business takeaways derived from the above

## Tools Used

- **MySQL** for querying and analysis
- Raw dataset dump: `olist_ecommerce_dump.sql`
- Analysis queries: `SQL_Target_project.sql`

## Key Insights

- Orders grew significantly from 2017 to 2018, reflecting strong platform growth.
- Order volume shows clear monthly seasonality, likely tied to seasonal/festival demand.
- Most orders are placed in the **afternoon and night**, indicating peak customer activity windows.
- A small number of states account for the majority of customers and revenue — order volume is geographically concentrated.
- Freight costs and delivery times vary significantly by state, pointing to regional logistics inefficiencies.
- Some states consistently receive orders **earlier than estimated**, suggesting strong logistics performance that could be a benchmark for others.
- **Credit card** payments and **installment (EMI) plans** are the dominant payment preference among customers.

## Recommendations

- Strengthen logistics and warehousing in states with the slowest delivery times.
- Set up regional fulfillment/distribution centers to reduce freight costs in high-cost states.
- Time marketing campaigns around identified peak months and peak ordering hours (afternoon/night).
- Prioritize expansion efforts in currently underperforming states with growth potential.
- Expand EMI and cashback offers, given strong customer preference for installment payments.
- Use high-performing (fast-delivery) states as an internal benchmark for logistics best practices elsewhere.

## Future Improvements / Scope for Extension

- **Product-level analysis**: incorporate `products.csv` to identify best-selling categories, and correlate product weight/dimensions with freight cost.
- **Customer sentiment analysis**: bring in `reviews.csv` to study the relationship between delivery delays, freight cost, and review scores — e.g., does late delivery correlate with lower ratings?
- **Seller performance**: analyze `sellers.csv` to identify high- and low-performing sellers by delivery time, order volume, and review score.
- **Cohort / retention analysis**: use `customer_unique_id` to study repeat purchase behavior and customer lifetime value.
- **Geospatial analysis**: use `geolocation.csv` with lat/long to map freight cost and delivery time patterns visually (e.g., in Tableau/Power BI).
- **Forecasting**: build on the year-over-year and monthly trend queries to forecast future order volume and revenue.
- **Dashboarding**: connect the query outputs to a BI tool (Power BI/Tableau) for an interactive, stakeholder-facing view of the insights.
- **Query robustness**: parameterize date ranges, add consistent `order_status` filtering (e.g., excluding cancelled/unavailable orders) across all revenue and delivery queries for more precise comparisons.

## Files in This Repository

- `SQL_Target_project.sql` — all analysis queries, organized by evaluation area, with inline comments describing each business question
- `olist_ecommerce_dump.sql` — raw database dump used to set up the schema and data
- `README.md` — this file
