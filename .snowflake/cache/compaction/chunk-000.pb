
A
pytools/__init__.py*
™±˘ÿ 7dbb957f754982b6dc45a1258cc0a495
‚
pytools/data_tools.pyúimport re
import pandas as pd
import np as np

class DDL:
    
    name = "Data Definition Language"
    
    def __init__(self, table, priority)
        self.table = table
        self.priority = priority
        
    def show_priority(self):
        return "table".{self.table}" has priority level".{self.priority}
        
ddl_providers = DDL("Providers",1)
ddl_orders = DDL("Orders",1)
ddl_customers = DDL("Customers",1)
        
if __name__ == "__main__":
    print("Testing DDL class construction", ddl_customers.show_priority())
    *
™±˘ÿ cc1e1f61a5d2f22ecdf08cfc989d226f
≥
	README.md˘# Telco-360
This project will involve an all-encompassing telecom b2b operation with imitation data from fictional companies.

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
	-Snowflake
	-dbt
*
™±˘ÿ 98593a008ca24a38410df9e4ee2cc1f3
œ
00_setup.sqlíUSE ROLE SYSADMIN;

--Create Governance DB/Tags/Stored Procedures Schemas--
CREATE OR REPLACE DATABASE T360_GOVERNANCE;

USE DATABASE T360_GOVERNANCE;
CREATE OR REPLACE SCHEMA T360_TAGS;
CREATE OR REPLACE TAG T360_GOVERNANCE.T360_TAGS.environment;
CREATE OR REPLACE TAG T360_GOVERNANCE.T360_TAGS.cost_center;
CREATE OR REPLACE TAG T360_GOVERNANCE.T360_TAGS.sensitivity;

CREATE OR REPLACE SCHEMA T360_PROCEDURES;

--Create TELCO Raw DB/schema--
CREATE OR REPLACE DATABASE T360_RAW;
CREATE OR REPLACE SCHEMA T360_RAW.DATA;

--Create Analytics DB/schema--
CREATE OR REPLACE DATABASE T360_ANALYTICS;
CREATE OR REPLACE SCHEMA T360_ANALYTICS.DATA;


USE ROLE ACCOUNTADMIN;

--Development arehouse for account setup/architecture

create warehouse if not exists T360_DEV_WH
    warehouse_size = xsmall
    initially_suspended = true
    auto_suspend = 60
    max_cluster_count = 4
    STATEMENT_QUEUED_TIMEOUT_IN_SECONDS = 58
    scaling_policy = 'ECONOMY'
    COMMENT = 'Business Intelligence warehouse for complex queries, separate from ingestion workload'
        WITH TAG (
        T360_GOVERNANCE.T360_TAGS.environment= 'development',
        T360_GOVERNANCE.T360_TAGS.cost_center = 'technology',
        T360_GOVERNANCE.T360_TAGS.sensitivity = 'restricted'
        );

--Loading warehouse for inital file staging/loading into tables
create warehouse if not exists T360_LOAD_WH
    warehouse_size = xsmall
    initially_suspended = true
    auto_suspend = 60;
    COMMENT = 'Business Intelligence warehouse for complex queries, separate from ingestion workload'
        WITH TAG (
        T360_GOVERNANCE.T360_TAGS.environment= 'development',
        T360_GOVERNANCE.T360_TAGS.cost_center = 'technology',
        T360_GOVERNANCE.T360_TAGS.sensitivity = 'restricted'
        );

--Business Intelligence warehouse for workload separation - more cluster regulation
create warehouse if not exists T360_INTELLIGENCE_WH
    warehouse_size = xsmall
    initially_suspended = true
    auto_suspend = 60
    max_cluster_count = 4
    STATEMENT_QUEUED_TIMEOUT_IN_SECONDS = 58
    scaling_policy = 'ECONOMY'
    COMMENT = 'Business Intelligence warehouse for complex queries, separate from ingestion workload'
        WITH TAG (
        T360_GOVERNANCE.T360_TAGS.environment = 'production',
        T360_GOVERNANCE.T360_TAGS.cost_center = 'sales'
        );

ALTER warehouse T360_LOAD_WH SET TAG 

        (T360_GOVERNANCE.T360_TAGS.environment = 'prod', 
        T360_GOVERNANCE.T360_TAGS.cost_center = 'information_technology');
ALTER warehouse T360_LOAD_WH SET AUTO_SUSPEND = 60;       

*
∫§ÉŸ bb510b2bb6064e4d8af9f543dd2d654c
”
01_roles.sqlñ
--Create Data Load role for LOAD_WH--
USE WAREHOUSE T360_DEV_WH;
USE ROLE SECURITYADMIN;
CREATE ROLE DATA_LOADER;
GRANT ROLE DATA_LOADER TO ROLE SYSADMIN;

--Warehouse Privileges to DATA_LOADER role--
GRANT USAGE ON WAREHOUSE t360_load_wh to role DATA_LOADER;
GRANT MONITOR ON WAREHOUSE t360_load_wh to role DATA_LOADER;
GRANT OPERATE ON WAREHOUSE t360_load_wh to role DATA_LOADER;

--Database, Schema, Table privileges to DATA_LOADER role--
--DB--
GRANT USAGE ON DATABASE T360_RAW to role DATA_LOADER;
GRANT MONITOR ON DATABASE T360_RAW to role DATA_LOADER;
--Schema--
GRANT USAGE ON SCHEMA T360_RAW.DATA to role DATA_LOADER;

--Table--
GRANT SELECT ON ALL TABLES IN SCHEMA T360_RAW.DATA to role DATA_LOADER;
GRANT SELECT ON FUTURE TABLES IN SCHEMA T360_RAW.DATA to role DATA_LOADER;
GRANT INSERT ON ALL TABLES IN SCHEMA T360_RAW.DATA to role DATA_LOADER;
GRANT INSERT ON FUTURE TABLES IN SCHEMA T360_RAW.DATA to role DATA_LOADER;
GRANT UPDATE ON ALL TABLES IN SCHEMA T360_RAW.DATA to role DATA_LOADER;
GRANT UPDATE ON FUTURE TABLES IN SCHEMA T360_RAW.DATA to role DATA_LOADER;

GRANT DELETE ON ALL TABLES IN SCHEMA T360_RAW.DATA to role DATA_LOADER;
GRANT DELETE ON FUTURE TABLES IN SCHEMA T360_RAW.DATA to role DATA_LOADER;
GRANT TRUNCATE ON ALL TABLES IN SCHEMA T360_RAW.DATA to role DATA_LOADER;
GRANT TRUNCATE ON FUTURE TABLES IN SCHEMA T360_RAW.DATA to role DATA_LOADER;
GRANT CREATE TABLE ON SCHEMA T360_RAW.DATA to role DATA_LOADER;

SHOW GRANTS TO ROLE DATA_LOADER;

CREATE ROLE GOVERNANCE_ADMIN;
GRANT ROLE GOVERNANCE_ADMIN TO ROLE SYSADMIN;
CREATE OR REPLACE ROLE GOVERNANCE_USER;
GRANT ROLE GOVERNANCE_USER TO ROLE GOVERNANCE_ADMIN;

--Database, Schema, Table privileges to GOVERNANCE_USER and GOVERNANCE_ADMIN roles--
--DB--
GRANT USAGE ON DATABASE T360_GOVERNANCE to role GOVERNANCE_USER;
GRANT MONITOR ON DATABASE T360_GOVERNANCE to role GOVERNANCE_ADMIN;

--Schema--
GRANT USAGE ON SCHEMA T360_GOVERNANCE.T360_TAGS to role GOVERNANCE_USER;
GRANT SELECT ON ALL TABLES IN SCHEMA T360_GOVERNANCE.T360_TAGS to role GOVERNANCE_USER;
GRANT SELECT ON FUTURE TABLES IN SCHEMA T360_GOVERNANCE.T360_TAGS to role GOVERNANCE_USER;

GRANT APPLY ON ALL TAGS IN SCHEMA T360_GOVERNANCE.T360_TAGS to role GOVERNANCE_USER
GRANT APPLY ON FUTURE TAGS IN SCHEMAT360_GOVERNANCE.T360_TAGS to role GOVERNANCE_USER

GRANT USAGE ON SCHEMA T360_GOVERNANCE.T360_PROCEDURES to role GOVERNANCE_USER;
GRANT CREATE STORED PROCEDURE ON SCHEMA T360_GOVERNANCE.T360_PROCEDURES to role GOVERNANCE_ADMIN;

--Full table privileges to governance admins
GRANT INSERT ON ALL TABLES IN SCHEMA T360_GOVERNANCE.T360_TAGS to role GOVERNANCE_ADMIN;
GRANT INSERT ON FUTURE TABLES IN SCHEMA T360_GOVERNANCE.T360_TAGS to role GOVERNANCE_ADMIN;
GRANT UPDATE ON ALL TABLES IN SCHEMA T360_GOVERNANCE.T360_TAGS to role GOVERNANCE_ADMIN;
GRANT UPDATE ON FUTURE TABLES IN SCHEMA T360_GOVERNANCE.T360_TAGS to role GOVERNANCE_ADMIN;

GRANT DELETE ON ALL TABLES IN SCHEMA T360_GOVERNANCE.T360_TAGS to role GOVERNANCE_ADMIN;
GRANT DELETE ON FUTURE TABLES IN SCHEMA T360_GOVERNANCE.T360_TAGS to role GOVERNANCE_ADMIN;
GRANT TRUNCATE ON ALL TABLES IN SCHEMA T360_GOVERNANCE.T360_TAGS to role GOVERNANCE_ADMIN;
GRANT TRUNCATE ON FUTURE TABLES IN SCHEMA T360_GOVERNANCE.T360_TAGS to role GOVERNANCE_ADMIN;

--Granting Apply privileges 
GRANT APPLY TAG ON ACCOUNT TO ROLE GOVERNANCE_ADMIN;






*
Õ£ÉŸ 39e684c120cd38cf8a2a05d148718195
◊
02_procedures.sqlïUSE WAREHOUSE T360_DEV_WH;
USE ROLE GOVERNANCE_ADMIN;
USE DATABASE T360_GOVERNANCE;
USE SCHEMA T360_PROCEDURES;

--Create Apply Tag function that can be delegated to low-level user without granting global apply
create or replace procedure APPLY_TAG (
   TARGET_TABLE VARCHAR, 
   TARGET_COLUMN VARCHAR, 
   TAG_NAME VARCHAR, 
   TAG_VALUE VARCHAR)

    RETURNS VARCHAR
    LANGUAGE SQL
    EXECUTE AS OWNER
    AS

    $$
    
    DECLARE
        sql VARCHAR;
    BEGIN
        IF (TARGET_TABLE IS NULL OR TRIM(TARGET_TABLE) = '') THEN 
        RETURN 'Error: Table name cannot be empty' 
        END IF;
    
        IF (TAG_NAME IS NULL OR TRIM(TAG_NAME) ='') THEN
        RETURN 'Error: Tag name cannot be empty'
        END IF;
    
        IF (TARGET_COLUMN IS NOT NULL AND TRIM(TARGET_COLUMN) !='') THEN
        sql := 'ALTER TABLE IDENTIFIER(?) MODIFY COLUMN IDENTIFIER(?) SET TAG IDENTIFIER(?) = ?';
        EXECUTE IMMEDIATE sql USING (TARGET_TABLE, TARGET_COLUMN, TAG_NAME, TAG_VALUE);
        RETURN Success: ' || TAG_NAME || ' Tag ' || TAG_VALUE ||' applied to column ' || TARGET_TABLE || '.' || TARGET_COLUMN ;
    
        ELSE
    
        sql := 'ALTER TABLE IDENTIFIER(?) SET TAG IDENTIFIER(?) = ?';
        EXECUTE IMMEDIATE sql USING (TARGET_TABLE,  TAG_NAME, TAG_VALUE);
        RETURN 'Success: ' || TAG_NAME || ' Tag ' || TAG_VALUE ||' applied to table ' || TARGET_TABLE;

        END IF;
    END
    $$;


*
ç£ÉŸ 2869a36a7bedaf87fa15a44ea154785a