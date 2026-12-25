-- Run once in Snowsight as an administrator. Replace <YOUR_USER> first.
-- transformer: developers and CI, writes to analytics_dev only.
-- transformer_prod: the deploy workflow, writes to analytics_prod only.
use role securityadmin;
create role if not exists transformer;
create role if not exists transformer_prod;
grant role transformer to role sysadmin;
grant role transformer_prod to role sysadmin;
grant role transformer to user <YOUR_USER>;

-- Service user for the deploy workflow. Do not grant transformer_prod to developers.
create user if not exists dbt_prod
    type = service default_role = transformer_prod default_warehouse = transforming;
grant role transformer_prod to user dbt_prod;

use role sysadmin;
create warehouse if not exists transforming
    warehouse_size = xsmall auto_suspend = 60 auto_resume = true initially_suspended = true;
create database if not exists analytics_dev;
create database if not exists analytics_prod;
grant usage on warehouse transforming to role transformer;
grant usage on warehouse transforming to role transformer_prod;
grant usage, create schema on database analytics_dev to role transformer;
grant usage, create schema on database analytics_prod to role transformer_prod;

-- Only if you ran an earlier version of this script, which gave transformer access to prod:
-- revoke usage, create schema on database analytics_prod from role transformer;

use role accountadmin;
grant imported privileges on database snowflake_sample_data to role transformer;
grant imported privileges on database snowflake_sample_data to role transformer_prod;

-- Key-pair login: paste the public key body, without the BEGIN/END lines.
-- This replaces any key already set in RSA_PUBLIC_KEY, so check first with: desc user <YOUR_USER>;
-- alter user <YOUR_USER> set rsa_public_key = '<PUBLIC_KEY_BODY>';
-- Use a different key pair for the deploy user:
-- alter user dbt_prod set rsa_public_key = '<PROD_PUBLIC_KEY_BODY>';
