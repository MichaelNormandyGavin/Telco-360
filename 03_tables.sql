--Creator Role to create table in raw database // data schema--
USE ROLE DATA_CREATOR;
USE WAREHOUSE T360_DEV_WH;
USE DATABASE T360_RAW;
USE SCHEMA T360_RAW.DATA;

--provider table for b2b--
CREATE OR REPLACE TABLE 

PROVIDERS(
    PROVIDER_ID     VARCHAR(15),
    PROVIDER_NAME	VARCHAR(255),
    PROVIDER_STATUS	VARCHAR(255),
    AKA_NAMES       VARCHAR(4000),
    DATE_ACTIVE	    DATE,
    DATE_INACTIVE	DATE
    )
    
    WITH TAG(
        T360_GOVERNANCE.T360_TAGS.SENSITIVITY = 'internal',
        T360_GOVERNANCE.T360_TAGS.COST_CENTER = 'core',
        T360_GOVERNANCE.T360_TAGS.ENVIRONMENT = 'development');

--Splitting out Alias table into separate lookup table to reduce row size and improve performance on joins--
CREATE OR REPLACE TABLE PROVIDER_ALIASES(
    PROVIDER_ID     VARCHAR(15),
    PROVIDER_ALIAS  VARCHAR(255)
    )
    
    WITH TAG(
        T360_GOVERNANCE.T360_TAGS.SENSITIVITY = 'internal',
        T360_GOVERNANCE.T360_TAGS.COST_CENTER = 'core',
        T360_GOVERNANCE.T360_TAGS.ENVIRONMENT = 'development');