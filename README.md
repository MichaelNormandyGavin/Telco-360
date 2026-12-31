# Telco-360

A Snowflake data platform for a fictional B2B telecom carrier, built around one business question:

**Which customers on expiring contracts sit outside our network footprint, and where should we build to win them?**

All data is synthetic, generated with Faker. No real companies or customers are involved.

## The business case

When a business customer sits outside a carrier's own network, the carrier pays a third party to serve them. If many of those contracts expire in the same area, building network there can turn leased service into owned service (on-net conversion) and open the market to new customers.

This project builds the platform that makes that analysis possible (ingestion, access control, governance, and cost controls) with an analytics layer on top.

Questions the platform is built to answer:

- How many customers are within 12 months of renewal? Within 6?
- Where are our off-net customers, and where do they cluster?
- How many customers terminate early or do not renew?

## Architecture

```text
Faker (Python) --CSV--> internal stage --COPY--> T360_RAW --dbt--> T360_ANALYTICS --> BI

T360_GOVERNANCE (tags, masking policies, audited tagging procedure) governs every layer
```

| Database | Purpose |
|---|---|
| `T360_RAW` | Landing zone. Tables loaded as-is from CSV. |
| `T360_ANALYTICS` | dbt-built models for analysis. |
| `T360_GOVERNANCE` | Tag definitions, masking policies, procedures, audit log. |

## What is built

| Area | Implementation |
|---|---|
| Cost control | Three warehouses split by workload (load, dev, BI), 60-second auto-suspend, each assigned a resource monitor that notifies at 80% and suspends at 90% and 100%. |
| Access control | Least-privilege role hierarchy (below). Every warehouse, database, schema, and table grant is scripted. |
| Authentication | Key-pair authentication for service users (loader, dbt). No passwords. Private keys are git-ignored. |
| Governance | Tags for environment, cost center, and sensitivity, with allowed values enforced by Snowflake. Sensitivity applied at column level. Tag-based masking policies hide restricted columns from every role except `PII_READER` and `GOVERNANCE_ADMIN`. |
| Delegated tagging | `APPLY_TAG` procedure lets low-privilege roles classify data without holding global `APPLY TAG`. Guard-railed (T360 objects and tags only) and audited. |
| Ingestion | Stage and file format, `PUT` to stage, `COPY INTO` with `MATCH_BY_COLUMN_NAME` and `ON_ERROR = ABORT_STATEMENT`. |
| Transformation | dbt Core project scaffolded in `Telco_360/`, with a dedicated service role (read-only on raw, build rights in analytics). |

### Roles

| Role | Can do |
|---|---|
| `DATA_LOADER` | Read/write the load stage, DML on raw tables, use the load warehouse. |
| `DATA_CREATOR` | Inherits `DATA_LOADER`. Creates tables, views, and stages in raw. |
| `DBT_ROLE` | Read-only on raw. Creates schemas and objects in analytics. |
| `GOVERNANCE_USER` | Reads tags. Calls `APPLY_TAG`. |
| `GOVERNANCE_ADMIN` | Creates and applies tags and masking policies. Owns the tagging procedure and audit log. |
| `PII_READER` | Sees restricted columns unmasked. |

## How sensitive data is protected

1. Every table carries `environment`, `cost_center`, and `sensitivity` tags, restricted to approved values.
2. Contact name, phone, and email columns are tagged `restricted`. Table-level tags stay `internal`, so names, cities, and industries remain usable for analysis.
3. Masking policies attached to the `sensitivity` tag (one for strings, one for numeric columns) mask `restricted` columns for every role except `PII_READER` and `GOVERNANCE_ADMIN`. Because dbt reads through `DBT_ROLE`, PII never reaches the analytics layer unmasked.
4. Classification happens through `APPLY_TAG`, which validates the target, relies on Snowflake to reject invalid tag values, and logs every call to `TAG_AUDIT`.
5. Masking is tested with `USE SECONDARY ROLES NONE`. A role-based masking policy sees every role active in the session, including secondary roles, so a test run with ambient roles can show unmasked data and hide a real problem.

### Verification

Same query, two roles, run with secondary roles disabled.

**`PII_READER`: restricted columns visible**

![PII_READER sees contact and email values](docs/masking_pii_reader.png)

**`DBT_ROLE`: restricted columns masked, names and cities still usable**

![DBT_ROLE sees masked contact and email values](docs/masking_dbt_role.png)

## Run order

| Script | Run as | What it does |
|---|---|---|
| `00a_monitor.sql` | `ACCOUNTADMIN` | Resource monitors |
| `00b_setup.sql` | `SYSADMIN` | Databases, tag definitions, warehouses |
| `01_roles.sql` | `SECURITYADMIN`, `SYSADMIN`, `ACCOUNTADMIN` | Roles, grants, loader service user |
| `02_procedures.sql` | `SYSADMIN`, then `GOVERNANCE_ADMIN` | Allowed tag values, audit table, `APPLY_TAG` |
| `03_tables.sql` | `DATA_CREATOR` | Raw tables with tags |
| `03b_masking.sql` | `SECURITYADMIN`, `SYSADMIN`, `GOVERNANCE_ADMIN`, `GOVERNANCE_USER` | `PII_READER`, masking policies, column classification, verification |
| `04_dbt.sql` | `SECURITYADMIN`, `SYSADMIN` | dbt role and service user |
| `05_stages.sql` | `SYSADMIN` | File format and stage |
| `06_raw_load.sql` | `DATA_LOADER` | `PUT` and `COPY INTO` |

`03b_masking.sql` runs after the tables exist and before data is loaded, so restricted columns are protected from the first row. Masking applies when data is read, not when it is loaded. Its verification queries return rows only after `06_raw_load.sql` has run.

`0000_scratch.sql` is for one-off fixes and is not part of deployment.

## Status

- [x] Environments, warehouses, resource monitors
- [x] Role hierarchy and key-pair service users
- [x] Tag governance, column-level masking, audited delegated tagging
- [x] Synthetic data generation and raw load (organizations, customer locations)
- [ ] dbt staging models and source definitions
- [ ] dbt marts: expiring contracts outside the footprint, expansion clusters
- [ ] dbt tests, documentation, and incremental geospatial model
- [ ] CI: `dbt build` on every push
- [ ] Dashboard answering the business question

## Setup notes

- Uses Snowflake Enterprise features (multi-cluster warehouses, masking policies).
- Generate a key pair for each service user. The public key goes in the `RSA_PUBLIC_KEY` setting. Private keys (`*.p8`, `*.pem`) are kept outside the repo.
- Python 3.12 virtual environment, chosen to resolve dependency conflicts between `dbt-core` and `metricflow`/`mashumaro`.
- `pytools/` generates synthetic organizations with Faker (written to `data/generated/`, git-ignored) and loads the provider table with `DATA_LOADER`.
- `PUT` needs a client such as SnowSQL or the Snowflake CLI. It does not run in Snowsight worksheets.
- Stage layout: one folder per table.

## Design decisions

- **Three warehouses by workload.** Loading, development, and BI queries do not compete, and each has its own credit cap.
- **Sensitivity at column level.** Tagging whole tables `restricted` would mask names and addresses that analysts need.
- **Owner's-rights tagging procedure with guardrails.** Delegation without handing out global privileges, bounded to T360 objects and tags, with an audit trail.
- **Separate dbt role.** Read-only on raw, so a bad model cannot modify source data.
- **Site and customer are the same entity for now.** Splitting them is a future consideration.