USE ROLE SYSADMIN;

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
create or replace warehouse T360_LOAD_WH
    warehouse_size = xsmall
    initially_suspended = true
    auto_suspend = 60
    max_cluster_count = 4
    STATEMENT_QUEUED_TIMEOUT_IN_SECONDS = 58
    scaling_policy = 'ECONOMY'
    COMMENT = 'Business Intelligence warehouse for complex queries, separate from ingestion workload'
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