# snowflake_analytics

dbt project on Snowflake, built on the `SNOWFLAKE_SAMPLE_DATA.TPCH_SF1` sample data.

## Setup

1. Create the virtual environment: `py -3.12 -m venv .venv`, then `.venv\Scripts\pip install -r requirements.txt`
2. Run `setup/snowflake_setup.sql` in Snowsight to create the roles, deploy user, warehouse and databases.
3. Copy `.env.example` to `.env` and fill in the account, user and private key path.
4. Test the connection and build:

```powershell
.\scripts\dbt.ps1 deps
.\scripts\dbt.ps1 debug
.\scripts\dbt.ps1 build
```

Lint with `.venv\Scripts\sqlfluff lint models tests`.

## Layout

| Folder | Purpose | Built as |
| --- | --- | --- |
| `models/staging` | Renamed source columns, one model per table | views |
| `models/intermediate` | Reusable logic | ephemeral |
| `models/marts` | Tables for reporting | tables, `fct_orders` incremental |
| `snapshots` | Customer history | SCD type 2 |
| `seeds` | Reference data | table |

## Environments

| Target | Role | Database | Schemas |
| --- | --- | --- | --- |
| dev | TRANSFORMER | ANALYTICS_DEV | `DBT_DEV_STAGING`, `DBT_DEV_MARTS`, ... |
| ci | TRANSFORMER | ANALYTICS_DEV | `CI_PR_<n>_...`, dropped when the PR closes |
| prod | TRANSFORMER_PROD | ANALYTICS_PROD | `STAGING`, `MARTS`, ... |

Only the `DBT_PROD` service user, used by the deploy workflow, should hold `TRANSFORMER_PROD`.

Each developer should set their own `SNOWFLAKE_SCHEMA`.

## GitHub Actions secrets

`SNOWFLAKE_ACCOUNT`, `SNOWFLAKE_USER`, `SNOWFLAKE_PRIVATE_KEY` (full key file text), and
`SNOWFLAKE_PRIVATE_KEY_PASSPHRASE` if the key is encrypted. Set them in two places:

- Repository secrets, used by CI: a user with the `TRANSFORMER` role.
- Secrets of the `production` environment, used by deploy: `DBT_PROD` and its own key. These override
  the repository secrets of the same name. If the CI key is encrypted and the prod key is not, use
  an encrypted prod key too, or the CI passphrase will be passed with it.

Limit the `production` environment to the `main` branch so other branches cannot read its secrets.
