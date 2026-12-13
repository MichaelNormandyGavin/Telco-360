USE ROLE SYSADMIN;

--Create Governance DB/Tags Schema--
CREATE OR REPLACE DATABASE T360_GOVERNANCE;
CREATE OR REPLACE SCHEMA T360_TAGS;
CREATE OR REPLACE TAG T360_GOVERNANCE.T360_TAGS.environment;
CREATE OR REPLACE TAG T360_GOVERNANCE.T360_TAGS.cost_center;

--Create TELCO Raw DB/schema--
CREATE OR REPLACE DATABASE T360_RAW;
CREATE OR REPLACE SCHEMA T360_RAW.DATA;

--Create Analytics DB/schema--
CREATE OR REPLACE DATABASE T360_ANALYTICS;
CREATE OR REPLACE SCHEMA T360_ANALYTICS.DATA;


USE ROLE ACCOUNTADMIN;

--Loading workhouse for inital file staging/loading into tables
create warehouse if not exists T360_LOAD_WH
    warehouse_size = xsmall
    initially_suspended = true
    auto_suspend = 60;
ALTER warehouse T360_LOAD_WH SET AUTO_SUSPEND = 60;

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
        T360_GOVERNANCE.T360_TAGS.environment = 'prod',
        T360_GOVERNANCE.T360_TAGS.cost_center = 'sales'
        );
USE WAREHOUSE T360_LOAD_WH;
