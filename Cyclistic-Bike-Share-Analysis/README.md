
# Cyclistic Bike-Share Analysis

## Project Overview

Cyclistic is a fictional bike-sharing company based in Chicago, United States. Launched in 2016, the company operates a fleet of 5,824 bicycles across 692 docking stations.

Cyclistic offers three pricing plans: single-ride passes, full-day passes, and annual memberships. Customers purchasing single-ride or full-day passes are classified as casual riders, while annual subscribers are classified as members.

## Business Problem

Cyclistic's financial analysts have determined that annual members are more profitable than casual riders. The company therefore wants to increase annual memberships by converting existing casual riders.

## Business Task

Analyze historical bike-trip data to identify differences in riding behavior between casual riders and annual members. The findings will support data-driven marketing strategies aimed at increasing annual memberships.

## Key Stakeholders

- **Lily Moreno:** Director of Marketing and project sponsor.
- **Marketing Analytics Team:** Responsible for analyzing data and developing insights.
- **Cyclistic Executive Team:** Responsible for reviewing and approving marketing recommendations.

## Tools

- **MySQL Workbench:** Data cleaning, transformation, and analysis.
- **Power BI or Tableau:** Data visualization and dashboard development.
- **Microsoft Word:** Project documentation.
- **GitHub:** Portfolio presentation and version control.

## Project Status

- [x] Ask — Define the business problem
- [x] Prepare — Obtain and understand the January 2025 dataset
- [x] Process — Clean and validate the January 2025 dataset
- [ ] Analyze — Identify riding patterns and differences
- [ ] Share — Develop visualizations
- [ ] Act — Provide business recommendations

## Data Cleaning — January 2025

The January 2025 Divvy bike-share dataset contained **138,628 trip records**. Data cleaning and validation were performed using MySQL Workbench.

### Key Cleaning Activities

- Checked ride identifiers for duplicates.
- Standardized missing station information by converting empty strings to SQL `NULL`.
- Converted trip timestamps from `TEXT` to `DATETIME(3)`.
- Validated trip durations and geographical coordinates.
- Preserved unusual trip durations for further evaluation.
- Retained all **138,628 records** in the cleaned dataset.

### Data Cleaning Deliverables

- [SQL Data Cleaning Script](01_january_data_cleaning.sql)
- [January 2025 Data Cleaning Report](January_Data_Cleaning_Report.md)

### Project Scope

This analysis focuses on January 2025. Because the dataset covers only one winter month, findings should not be generalized to year-round riding patterns without additional data.
