Urban Mobility Analytics – Bengaluru (Rapido Ride Services)

Project Overview
This project analyzes urban mobility patterns in Bengaluru using Rapido ride service data to understand demand behavior, pricing efficiency, congestion impact, and operational performance.  

The objective is to simulate a real-world analytics use case where city-level ride data is transformed into actionable business insights for operations, pricing, and service optimization teams.

The project is implemented using **PostgreSQL for data modeling and SQL analytics**, and **Power BI for interactive dashboarding**, reflecting industry-standard data analyst workflows.

---

Business Objectives
- Analyze ride demand patterns across time and locations
- Evaluate pricing efficiency across services and peak periods
- Identify congestion-prone areas using a derived congestion index
- Understand cancellation behavior and operational bottlenecks
- Present insights in a decision-friendly Power BI dashboard

---

Tools & Technologies
- PostgreSQL (pgAdmin)
- SQL (CTEs, aggregations, window functions, indexing)
- GitHub (version control & documentation)

---

Dataset Description
- Source: Publicly available Rapido ride dataset (Kaggle)
- Geography: Bengaluru, India
- Size: ~50,000 ride records
- Key attributes:
  - Service type (Bike / Auto / Cab)
  - Ride status (Completed / Cancelled)
  - Source and destination areas
  - Distance and duration
  - Fare components and payment method
  - Date and time of ride

No external traffic dataset was used; instead, congestion was derived analytically from ride performance metrics.

---

Data Modeling Approach
A star schema was designed for analytical efficiency:

Fact Tables
- `rides_fact` – ride-level operational data
- `fare_fact` – pricing and fare components

Dimension Tables
- `services_dim` – service categories
- `locations_dim` – Bengaluru areas
- `ride_time_band` – peak vs off-peak classification

Derived Table
- `congestion_index` – internally calculated congestion proxy using ride duration per kilometer

This structure enables scalable analytics and clean Power BI integration.

---

Key Analytical Themes
- Demand Analysis: Ride volume by hour, date, and service
- Pricing Efficiency: Fare per km and fare per minute across services
- Congestion Analysis: Area-level and time-based congestion patterns
- Operational Insights: Cancellation rates by service, location, and congestion level

All analysis is performed using optimized SQL queries in PostgreSQL.

---

Key Outcomes & Insights
- Identified peak-hour congestion zones with reduced pricing efficiency
- Observed higher cancellation rates in high-congestion areas
- Highlighted services with better fare realization during off-peak periods
- Demonstrated how congestion impacts both ride duration and customer behavior

---

Repository Structure
rapido-urban-mobility-analytics/
│
├── sql/
│ ├── schema.sql # Database schema
│ ├── analytics_queries.sql # SQL analytical queries
│
└── README.md

---

This project demonstrates:
- Strong SQL-based analytical thinking
- Ability to design analytical data models
- Business-oriented insight generation
- End-to-end workflow from raw data to executive dashboards

It is designed to reflect real-world expectations for an entry-level Data Analyst / Business Analyst role.
 

