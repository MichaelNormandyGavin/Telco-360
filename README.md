# Telco-360
This project involves an all-encompassing telecom b2b operation with imitation data from fictional companies.

Run script in this order:

-00a_monitor.sql as ACCOUNTADMIN
-00b_setup.sql as SYSADMIN
-01_roles.sql as SYSADMIN/SECURITY_ADMIN
-02_procedures.sql as GOVERNANCE_ADMIN
-03_tables.sql as DATA_CREATOR
-03b_masking.sql as GOVERNANCE_ADMIN
-04_dbt.sql as SECURITY_ADMIN
-05_stages.sql as SYSADMIN
-06_raw_load.sql as DATA_LOADER

Planned:

-dbt_project.yml with following business questions:


-Circuit inventory with expiring contract dates and geolocations to identify likely on-net conversion opportunities.
	-How many customers are within one year of renewal? 6 months?
	-Where are our off-net customers located for potential market expansion?
	-How many of our customers are terminating service within contract period or not renewing?

-Competitor Analysis:
	-Pricing -> Project Pipeline
	-Inventory Management
	-Customer Retention
	
-Internal Analysis:
	-Service Delivery Efficiency
	-Customer Conversion -> On Net
	-Geographic Expansion Opportunities

-Stack:
	-Python
		venv runs on Python 3.12 to resolve dependencies between dbt-core and metricflow/mashumaro
		pytools for writing complex DML operations for initial business data
		-data_generate
			-created function to generate fake organization records using faker library function to save output to csv in data/generated (in gitignore)
		-data_load
			-DML operation for provider table using DATA_LOADER role
		
	-Snowflake
	-dbt

-Customer/Org structure
	-generate org structure via Faker library and use random choice generator for location count. That then iterates to the child customer table with org_id linked. For now, site and customer are synonymous with one another. Consideration for splitting those in the future.

-Stages
	-Stage for ingesting customer/org data from csv files. One folder per file/table. Loading stage using PUT commands instead of using Snowflake CLI.
