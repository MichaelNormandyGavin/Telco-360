--Creator Role to create table in raw database // data schema--
USE ROLE DATA_CREATOR;
USE WAREHOUSE T360_DEV_WH;
USE DATABASE T360_RAW;
USE SCHEMA T360_RAW.DATA;

--internal org structure--

CREATE TABLE if not exists

--parent market table--

T360_MARKETS (
    MARKET_ID               INTEGER,
    MARKET_NAME             VARCHAR(255),
    MARKET_BILLING_CODE     VARCHAR(10)
    )

WITH TAG(
        T360_GOVERNANCE.T360_TAGS.SENSITIVITY = 'internal',
        T360_GOVERNANCE.T360_TAGS.COST_CENTER = 'core',
        T360_GOVERNANCE.T360_TAGS.ENVIRONMENT = 'development');

--child district table--

T360_DISTRICTS (
    PARENT_MARKET_ID        INTEGER,
    DISTRICT_ID             INTEGER,
    DISTRICT_NAME           VARCHAR(255)
    DISTRICT_BILLING_CODE   VARCHAR(10)
    )

WITH TAG(
        T360_GOVERNANCE.T360_TAGS.SENSITIVITY = 'internal',
        T360_GOVERNANCE.T360_TAGS.COST_CENTER = 'core',
        T360_GOVERNANCE.T360_TAGS.ENVIRONMENT = 'development');
        
--provider table for b2b--
CREATE TABLE if not exists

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
CREATE TABLE if not exists 

PROVIDER_ALIASES(
    PROVIDER_ID     VARCHAR(15),
    PROVIDER_ALIAS  VARCHAR(255)
    )
    
    WITH TAG(
        T360_GOVERNANCE.T360_TAGS.SENSITIVITY = 'internal',
        T360_GOVERNANCE.T360_TAGS.COST_CENTER = 'core',
        T360_GOVERNANCE.T360_TAGS.ENVIRONMENT = 'development');

--Project Milestone for interval analysis--
CREATE TABLE if not exists

PROJECT_MILESTONES(
    MILESTONE_NAME  VARCHAR(255),
    MILESTONE_OWNER VARCHAR(255),
    REF_ORDER       INTEGER 
    )
    
    WITH TAG(
        T360_GOVERNANCE.T360_TAGS.SENSITIVITY = 'internal',
        T360_GOVERNANCE.T360_TAGS.COST_CENTER = 'core',
        T360_GOVERNANCE.T360_TAGS.ENVIRONMENT = 'development');
    );

--Organization/Customer Table creation below--
CREATE TABLE if not exists

CUSTOMER_ORGANIZATION (

    ORG_ID VARCHAR(10),
    ORG_NAME VARCHAR(255),
    ORG_CONTACT VARCHAR(255),
    ORG_PHONE VARCHAR(255),
    ORG_SEGMENT VARCHAR(255),
    ORG_INDUSTRY VARCHAR(255),

    ORG_EMAIL VARCHAR(255),
    ORG_LATITUDE FLOAT,
    ORG_LONGITUDE FLOAT,
    ORG_CITY VARCHAR(255),
    ORG_STATE VARCHAR(255),
    ORG_ZIP VARCHAR(15),
    ORG_ADDRESS VARCHAR(255)
)

WITH TAG(
        T360_GOVERNANCE.T360_TAGS.SENSITIVITY = 'internal',
        T360_GOVERNANCE.T360_TAGS.COST_CENTER = 'core',
        T360_GOVERNANCE.T360_TAGS.ENVIRONMENT = 'development');
    );