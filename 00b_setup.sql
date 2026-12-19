USE ROLE SYSADMIN;

--Create Governance DB/Tags/Stored Procedures Schemas--
CREATE DATABASE if not exists T360_GOVERNANCE;

USE DATABASE T360_GOVERNANCE;
CREATE SCHEMA if not exists T360_TAGS;
CREATE TAG if not exists T360_GOVERNANCE.T360_TAGS.environment;
CREATE TAG if not exists T360_GOVERNANCE.T360_TAGS.cost_center;
CREATE TAG if not exists T360_GOVERNANCE.T360_TAGS.sensitivity;

CREATE  SCHEMA if not exists T360_PROCEDURES;

--Create TELCO Raw DB/schema--
CREATE DATABASE if not exists T360_RAW;
CREATE SCHEMA if not exists T360_RAW.DATA;

--Create Analytics DB/schema--
CREATE DATABASE if not exists T360_ANALYTICS;
CREATE SCHEMA if not exists T360_ANALYTICS.DATA;



--Warehouse Creation--
---Development warehouse---
create warehouse if not exists T360_DEV_WH
    warehouse_size = xsmall
    initially_suspended = true
    auto_suspend = 60
    max_cluster_count = 4
    scaling_policy = 'ECONOMY'
    COMMENT = 'Development warehouse for testing new features and architecture'
        WITH TAG (
        T360_GOVERNANCE.T360_TAGS.environment= 'development',
        T360_GOVERNANCE.T360_TAGS.cost_center = 'technology',
        T360_GOVERNANCE.T360_TAGS.sensitivity = 'restricted'
        );

---Loading warehouse for inital file staging/loading into tables--
create warehouse if not exists T360_LOAD_WH
    warehouse_size = xsmall
    initially_suspended = true
    auto_suspend = 60
    max_cluster_count = 4
    scaling_policy = 'ECONOMY'
    COMMENT = 'Ingestion Warehouse used primarily for staging and updating tables'
        WITH TAG (
        T360_GOVERNANCE.T360_TAGS.environment= 'staging',
        T360_GOVERNANCE.T360_TAGS.cost_center = 'technology',
        T360_GOVERNANCE.T360_TAGS.sensitivity = 'internal'
        );

---Business Intelligence warehouse for workload separation - more cluster regulation---
create warehouse if not exists T360_INTELLIGENCE_WH
    warehouse_size = xsmall
    initially_suspended = true
    auto_suspend = 60
    max_cluster_count = 6
    scaling_policy = 'ECONOMY'
    COMMENT = 'Business Intelligence warehouse for complex queries, separate from ingestion workload'
        WITH TAG (
        T360_GOVERNANCE.T360_TAGS.environment = 'development',
        T360_GOVERNANCE.T360_TAGS.cost_center = 'sales',
        T360_GOVERNANCE.T360_TAGS.sensitivity = 'internal'
        );

ALTER WAREHOUSE T360_INTELLIGENCE_WH SET RESOURCE_MONITOR = five_cred_daily;
ALTER WAREHOUSE T360_LOAD_WH  SET RESOURCE_MONITOR = one_cred_daily;
ALTER WAREHOUSE T360_DEV_WH SET RESOURCE_MONITOR = fifty_cred_monthly;

--Checking tags on information_schema
SELECT * FROM TABLE(T360_RAW.INFORMATION_SCHEMA.TAG_REFERENCES('T360_INTELLIGENCE_WH','WAREHOUSE'));

SELECT * FROM TABLE(RESULT_SCAN(LAST_QUERY_ID()));