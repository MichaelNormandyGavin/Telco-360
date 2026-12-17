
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
~
03_tables.sqlA--Creator Role to create table in raw database // data schema--

*
ƒÀçŸ cff63cb9335c89dbe6ab69ed59ed4902
ﬁ
02_procedures.sqlúUSE WAREHOUSE T360_DEV_WH;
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
            RETURN 'Error: Table name cannot be empty';
            END IF;
        
            IF (TAG_NAME IS NULL OR TRIM(TAG_NAME) ='') THEN
            RETURN 'Error: Tag name cannot be empty';
            END IF;
        
            IF (TARGET_COLUMN IS NOT NULL AND TRIM(TARGET_COLUMN) !='') THEN
            sql := 'ALTER TABLE IDENTIFIER(?) MODIFY COLUMN IDENTIFIER(?) SET TAG IDENTIFIER(?) = ?';
            EXECUTE IMMEDIATE sql USING (TARGET_TABLE, TARGET_COLUMN, TAG_NAME, TAG_VALUE);
            RETURN 'Success: ' || TAG_NAME || ' Tag ' || TAG_VALUE || ' applied to column ' || TARGET_TABLE || '.' || TARGET_COLUMN ;
        
            ELSE
        
            sql := 'ALTER TABLE IDENTIFIER(?) SET TAG IDENTIFIER(?) = ?';
            EXECUTE IMMEDIATE sql USING (TARGET_TABLE,  TAG_NAME, TAG_VALUE);
            RETURN 'Success: ' || TAG_NAME || ' Tag ' || TAG_VALUE ||' applied to table ' || TARGET_TABLE;
    
            END IF;
        END;
    $$;

GRANT USAGE ON PROCEDURE T360_GOVERNANCE.T360_PROCEDURES.APPLY_TAG(VARCHAR, VARCHAR, VARCHAR, VARCHAR) TO ROLE GOVERNANCE_USER;

--USE ROLE GOVERNANCE_USER;
--CALL T360_GOVERNANCE.T360_PROCEDURES.APPLY_TAG('T360_RAW.DATA.PROVIDERS', '', 'T360_GOVERNANCE.T360_TAGS.ENVIRONMENT', 'production');*
⁄ çŸ 707faa19073f392ff3ab949e99187d0c
ï
00_setup.sqlÿUSE ROLE SYSADMIN;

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
    COMMENT = 'Development warehouse for testing new features and architecture'
        WITH TAG (
        T360_GOVERNANCE.T360_TAGS.environment= 'development',
        T360_GOVERNANCE.T360_TAGS.cost_center = 'technology',
        T360_GOVERNANCE.T360_TAGS.sensitivity = 'restricted'
        );

--Loading warehouse for inital file staging/loading into tables
create or replace warehouse T360_LOAD_WH
    warehouse_size = xsmall
    initially_suspended = true
    auto_suspend = 60
    max_cluster_count = 4
    STATEMENT_QUEUED_TIMEOUT_IN_SECONDS = 58
    scaling_policy = 'ECONOMY'
    COMMENT = 'Ingestion Warehouse used primarily for staging and updating tables'
        WITH TAG (
        T360_GOVERNANCE.T360_TAGS.environment= 'staging',
        T360_GOVERNANCE.T360_TAGS.cost_center = 'technology',
        T360_GOVERNANCE.T360_TAGS.sensitivity = 'internal'
        );

--Business Intelligence warehouse for workload separation - more cluster regulation
create or replace warehouse T360_INTELLIGENCE_WH
    warehouse_size = xsmall
    initially_suspended = true
    auto_suspend = 60
    max_cluster_count = 4
    STATEMENT_QUEUED_TIMEOUT_IN_SECONDS = 58
    scaling_policy = 'ECONOMY'
    COMMENT = 'Business Intelligence warehouse for complex queries, separate from ingestion workload'
        WITH TAG (
        T360_GOVERNANCE.T360_TAGS.environment = 'production',
        T360_GOVERNANCE.T360_TAGS.cost_center = 'sales',
        T360_GOVERNANCE.T360_TAGS.sensitivity = 'confidential'
        );

--Checking tags on information_schema
SELECT * FROM TABLE(T360_RAW.INFORMATION_SCHEMA.TAG_REFERENCES('T360_INTELLIGENCE_WH','WAREHOUSE'));

SELECT * FROM TABLE(RESULT_SCAN(LAST_QUERY_ID()));*
Ÿ≈çŸ 35069a6cc9cd41b064145bd6256f09a1