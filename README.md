# Telco-360
This project will involve an all-encompassing telecom b2b operation with imitation data from fictional companies.

Run script in this order:

00a_monitor.sql as ACCOUNTADMIN
00b_setup.sql as SYSADMIN
01_roles.sql
02_procedures.sql as GOVERNANCE_ADMIN
03_tables.sql as DATA_CREATOR
04_dbt.sql

First business case is to create a circuit inventory with expiring contract dates and geolocations to identify likely on-net conversion opportunities.

Questions to explore:

	How many customers are within one year of renewal? 6 months?
	Where are our off-net customers located for potential market expansion?
	How many of our customers are terminating service within contract period or not renewing?

Competitor Analysis:
	-Pricing -> Project Pipeline
	-Inventory Management
	-Customer Retention
	
Internal Analysis:
	-Service Delivery Efficiency
	-Customer Conversion -> On Net
	-Geographic Expansion Opportunities

Stack:
	-Python
		venv runs on Python 3.12 to resolve dependencies between dbt-core and metricflow/mashumaro
		pytools for writing complex DML operations for initial business data
	-Snowflake
	-dbt

Python
	data_generate
		created function to generate fake organization records using faker library
		function to save output to csv in data/generated (in gitignore)

Customer/Org structure
	generate org structure and use random choice generator for location count. That then iterates to the child customer table with org_id linked. For now, site and customer are synonymous with one another. Consideration for splitting those in the future.

Stages
	-Stage for ingesting customer/org data from csv files. One folder per file/table. Loading stage using PUT commands instead of using Snowflake CLI.
	-Stage for ingesting project data from csv will use python script instead of Snowflake SQL DML