USE ROLE SYSADMIN;

ALTER TAG T360_GOVERNANCE.T360_TAGS.ENVIRONMENT ADD ALLOWED_VALUES 'development', 'staging', 'production';
ALTER TAG T360_GOVERNANCE.T360_TAGS.COST_CENTER ADD ALLOWED_VALUES 'technology', 'sales', 'core', 'engineering', 'marketing', 'finance';
ALTER TAG T360_GOVERNANCE.T360_TAGS.SENSITIVITY ADD ALLOWED_VALUES 'public', 'internal', 'restricted', 'confidential';

GRANT CREATE TABLE ON SCHEMA T360_GOVERNANCE.T360_PROCEDURES TO ROLE GOVERNANCE_ADMIN;

USE ROLE GOVERNANCE_ADMIN;
USE WAREHOUSE T360_DEV_WH;

USE DATABASE T360_GOVERNANCE;
USE SCHEMA T360_PROCEDURES;

--Audit table to track tag application events for governance purposes

CREATE TABLE IF NOT EXISTS T360_GOVERNANCE.T360_PROCEDURES.TAG_AUDIT (
    EVENT_TS TIMESTAMP_LTZ DEFAULT CURRENT_TIMESTAMP(),
    CALLED_BY VARCHAR,
    INVOKER_ROLE VARCHAR,
    TARGET_TABLE VARCHAR,
    TARGET_COLUMN VARCHAR,
    TAG_NAME VARCHAR,
    TAG_VALUE VARCHAR,
    STATUS VARCHAR,
    MESSAGE VARCHAR
);

--Create Apply Tag function that can be delegated to low-level user without granting global apply
create or replace procedure APPLY_TAG (
   TARGET_TABLE VARCHAR,    --Database.Schema.<table_name> format
   TARGET_COLUMN VARCHAR, 
   TAG_NAME VARCHAR,        --T360_GOVERNANCE.T360_TAGS.<tag_name> format
   TAG_VALUE VARCHAR)

    RETURNS VARCHAR
    LANGUAGE SQL
    EXECUTE AS OWNER
    AS

    $$
    
        DECLARE
            sql_text VARCHAR;
            error_message VARCHAR;
        BEGIN
            --Validate T360 objects and tag name/value before applying tag to table or column
            IF (TARGET_TABLE IS NULL 
                OR ARRAY_SIZE(SPLIT(TARGET_TABLE, '.')) != 3
                OR NOT STARTSWITH(TRIM(TARGET_TABLE), 'T360_')) THEN 
                RETURN 'Error: target must follow DATABASE.SCHEMA.TABLE format inside a T360 database';
            END IF;
            
            --Validate tag name and value from governance schema
            IF (TAG_NAME IS NULL 
                OR NOT STARTSWITH(UPPER(TRIM(TAG_NAME)), 'T360_GOVERNANCE.T360_TAGS.')) THEN
                RETURN 'Error: tag must exist in T360_GOVERNANCE.T360_TAGS schema and follow T360_GOVERNANCE.T360_TAGS.<tag_name> format';
            END IF;
        
            IF (TARGET_COLUMN IS NOT NULL AND TRIM(TARGET_COLUMN) != '') THEN

                -- Column-level SET TAG does not accept bind variables, so each part is
                -- validated against a strict pattern before it is concatenated.
            IF (NOT REGEXP_LIKE(TARGET_COLUMN, '[A-Za-z_][A-Za-z0-9_]*')) THEN
                RETURN 'Error: column must be a plain identifier (letters, digits, underscore)';
            END IF;

            IF (NOT REGEXP_LIKE(TARGET_TABLE, '[A-Za-z0-9_]+[.][A-Za-z0-9_]+[.][A-Za-z0-9_]+')
                OR NOT REGEXP_LIKE(TAG_NAME,    '[A-Za-z0-9_]+[.][A-Za-z0-9_]+[.][A-Za-z0-9_]+')
                OR NOT REGEXP_LIKE(TAG_VALUE,   '[A-Za-z0-9_ -]+')) THEN
                RETURN 'Error: table and tag must be three-part plain names; value may use letters, digits, underscore, space, hyphen';
            END IF;

            sql_text := 'ALTER TABLE ' || TARGET_TABLE
             || ' MODIFY COLUMN ' || TARGET_COLUMN
             || ' SET TAG ' || TAG_NAME
             || ' = ''' || TAG_VALUE || '''';
                EXECUTE IMMEDIATE :sql_text;

            ELSE
                sql_text := 'ALTER TABLE IDENTIFIER(?) SET TAG IDENTIFIER(?) = ?';
                EXECUTE IMMEDIATE :sql_text USING (TARGET_TABLE, TAG_NAME, TAG_VALUE);
            END IF;

            --Tag audit logging for successful entries
            INSERT INTO T360_GOVERNANCE.T360_PROCEDURES.TAG_AUDIT (
                CALLED_BY,
                INVOKER_ROLE,
                TARGET_TABLE,
                TARGET_COLUMN,
                TAG_NAME,
                TAG_VALUE,
                STATUS,
                MESSAGE
            )
            VALUES (
                CURRENT_USER(),
                INVOKER_ROLE(),
                :TARGET_TABLE,
                :TARGET_COLUMN,
                :TAG_NAME,
                :TAG_VALUE,
                'Success',
                'Tag applied successfully'
            );
            RETURN 'Success: ' || TAG_NAME || ' tag ' || TAG_VALUE || ' applied to ' || TARGET_TABLE || COALESCE(NULLIF('.' || TRIM(TARGET_COLUMN), '.'), '');
        EXCEPTION

            --Tag Audit logging for failed entries
            WHEN OTHER THEN
                error_message := SQLERRM;
                INSERT INTO T360_GOVERNANCE.T360_PROCEDURES.TAG_AUDIT (
                    CALLED_BY,
                    INVOKER_ROLE,
                    TARGET_TABLE,
                    TARGET_COLUMN,
                    TAG_NAME,
                    TAG_VALUE,
                    STATUS,
                    MESSAGE
                )
                VALUES (
                    CURRENT_USER(),
                    INVOKER_ROLE(),
                    :TARGET_TABLE,
                    :TARGET_COLUMN,
                    :TAG_NAME,
                    :TAG_VALUE,
                    'Failure',
                    :error_message
                );
                RETURN 'Error: ' || :error_message;

        END;
    $$;

GRANT USAGE ON PROCEDURE T360_GOVERNANCE.T360_PROCEDURES.APPLY_TAG(VARCHAR, VARCHAR, VARCHAR, VARCHAR) TO ROLE GOVERNANCE_USER;


--Low-level user can now call the procedure to apply tags without having global apply privileges

USE ROLE GOVERNANCE_USER;
CALL T360_GOVERNANCE.T360_PROCEDURES.APPLY_TAG('T360_RAW.DATA.PROVIDERS', '', 'T360_GOVERNANCE.T360_TAGS.ENVIRONMENT', 'production');