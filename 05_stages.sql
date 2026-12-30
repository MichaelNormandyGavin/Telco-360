USE ROLE SYSADMIN;

CREATE file format if not exists t360_raw.data.load_csv
    TYPE = 'CSV'
    FIELD_OPTIONALLY_ENCLOSED_BY = '"'
    PARSE_HEADER = TRUE
    NULL_IF = ('', 'NULL')
    TRIM_SPACE = TRUE
    EMPTY_FIELD_AS_NULL = TRUE
    ERROR_ON_COLUMN_COUNT_MISMATCH = TRUE
    COMPRESSION = AUTO;

Create stage if not exists t360_raw.data.load_stage
    FILE_FORMAT = t360_raw.data.load_csv
    COMMENT = 'Stage for loading CSV files into raw database - one folder per table';

ALTER STAGE t360_raw.data.load_stage SET FILE_FORMAT = t360_raw.data.load_csv;

GRANT USAGE ON FILE FORMAT T360_RAW.DATA.LOAD_CSV TO ROLE DATA_LOADER;
GRANT READ, WRITE ON STAGE T360_RAW.DATA.LOAD_STAGE TO ROLE DATA_LOADER;
GRANT READ, WRITE ON STAGE T360_RAW.DATA.LOAD_STAGE TO ROLE DATA_CREATOR;