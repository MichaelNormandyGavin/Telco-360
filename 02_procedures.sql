USE WAREHOUSE T360_DEV_WH;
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
--CALL T360_GOVERNANCE.T360_PROCEDURES.APPLY_TAG('T360_RAW.DATA.PROVIDERS', '', 'T360_GOVERNANCE.T360_TAGS.ENVIRONMENT', 'production');