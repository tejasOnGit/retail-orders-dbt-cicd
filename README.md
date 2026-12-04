# retail-orders-dbt-cicd
A proof of concept for retail order analytics on Databricks, using dbt and GitHub Actions to validate pull requests and deploy reporting models to a demo environment.

## How it works

- **Pull request CI** loads 300 synthetic orders from `seeds/orders.csv` and runs dbt in `workspace.orders_poc_2_ci`. The staging tests check for missing and duplicate order IDs. A reconciliation test compares daily order counts and paid revenue with staging.
- **Post-merge deployment** runs when `main` is updated. dbt reads all 100,000 orders from `workspace.default.orders_full` and builds `stg_orders` and `rpt_daily_orders` in `workspace.orders_poc_2_demo`. The report groups orders by date, region, and sales channel.

## Demo walkthrough

1. Open the duplicate-order PR. The first run loaded 301 rows, flagged one duplicate ID, and skipped the reporting model and reconciliation test. Pushing the revert triggered a new CI run on the same PR and loaded 300 rows and finished with `PASS=6 ERROR=0 SKIP=0`. [PR #1 and check history](https://github.com/tejasOnGit/retail-orders-dbt-cicd/pull/1)
2. Show the deployment PR and its merge into `main` at commit `732c365`. In **dbt Post-Merge Build #1**, open **Build and test reporting views**. The log shows two views built and four tests passed, including `full_orders_baseline`. [PR #2](https://github.com/tejasOnGit/retail-orders-dbt-cicd/pull/2) · [Deployment workflow history](https://github.com/tejasOnGit/retail-orders-dbt-cicd/actions/workflows/dbt-deploy.yml)

| Full-data metric | Verified result |
| --- | ---: |
| Orders | 100,000 |
| Daily reporting rows | 1,080 |
| Paid revenue (USD) | $22,709,655.00 |

## GitHub Actions setup

The workflows use repository variables `DATABRICKS_HOST` and `DATABRICKS_HTTP_PATH`, plus the GitHub Actions secret `DBT_ENV_SECRET_DATABRICKS_TOKEN`. The token needs SQL write access to build the dbt models.
