# flex-bigquery-meta

This meta-repository groups independent Git repositories for the Flex BigQuery
pipeline. [meta](https://github.com/gitkb/meta) manages the child repositories
listed in [`.meta.yaml`](.meta.yaml).

## Repositories

| Repository | Purpose |
| --- | --- |
| [terraform-google-bigquery-datastream](https://github.com/navikt/terraform-google-bigquery-datastream) | Terraform module for one Cloud SQL (PostgreSQL) to BigQuery Datastream pipeline. |
| [flex-bigquery-terraform](https://github.com/navikt/flex-bigquery-terraform) | Uses a tagged module version and creates BigQuery datasets and views. |
| [flex-bigquery-soda](https://github.com/navikt/flex-bigquery-soda) | Runs Soda checks on the streamed tables and on the views in `soda_dataset`. |

`documentation/` and `tasks/` belong to this repository, not to child repositories.

### Responsibilities

- `terraform-google-bigquery-datastream` creates one pipeline for each module
  instance: a BigQuery dataset, a proxy VM with Cloud SQL Auth Proxy, a
  connection profile and a stream. The default staleness is `3600s`. Other
  teams also use the module, so do not change the defaults.
- `flex-bigquery-terraform` has two root configs, `dev/` (`flex-dev-2b16`) and
  `prod/` (`flex-prod-af40`). It calls the module once for each application in
  `datastreams.tf`. It also creates `flex_dataset`, `soda_dataset` and the
  external connections to Cloud SQL. CI applies `main` to `dev` and `prod`.
- `flex-bigquery-soda` deploys a Naisjob to `prod-gcp`. The job reads
  `flex-prod-af40` only. It runs one time on deploy and then every day at
  04:00 (cluster time). It sends the results to Slack.

## Dataflow

1. A Nais application writes to its PostgreSQL database in Cloud SQL.
2. Datastream reads the changes from the replication slot through the proxy
   VM.
3. Datastream writes the changes to the `public_*` tables in the
   `<application>_datastream` dataset.
4. BigQuery applies the changes to the tables at most `max_staleness` after
   they occur.
5. Views in `flex_dataset` read the streamed tables. Other teams use them as
   data products on Datamarkedsplassen.
6. Views in `soda_dataset` read the streamed tables. Most reconciliation views
   also read Cloud SQL directly with `EXTERNAL_QUERY` and compare the two.
7. Soda reads the streamed tables (freshness checks) and the views in
   `soda_dataset` (business and reconciliation checks).

```text
Cloud SQL ──▶ Datastream ──▶ *_datastream tables ──▶ flex_dataset views
    │                               │
    │                               ▼
    └──── EXTERNAL_QUERY ─────▶ soda_dataset views ──▶ Soda ──▶ Slack
```

## Staleness

All streams in `dev/` and `prod/` set `bigquery_table_freshness = "21600s"`.
Thus the streamed tables have `max_staleness = INTERVAL 6 HOUR`. A query on a
streamed table can return data that is up to 6 hours old. `EXTERNAL_QUERY` has
no staleness.

The stream setting applies only to tables that Datastream creates. To change
the staleness of an existing table, run `ALTER TABLE ... SET OPTIONS
(max_staleness = ...)` with `bq`. Terraform does not manage the streamed
tables.

## Invariants

A change must keep these rules. If a change breaks one of them, Soda gives
false alerts or misses errors.

- A reconciliation cutoff must be at least the staleness plus 1 hour. With 6
  hours staleness, the cutoff is 7 hours.
- A time window of N hours on a streamed table sees only the changes until the
  staleness ago. N minus the staleness must still detect the error.
- A freshness threshold must be larger than the staleness. With a threshold of
  24 hours, a table must get new data from 24 to 6 hours before the run.
- The Soda schedule must check every reconciliation window at least one time.
  The job runs every day, because a weekday schedule leaves a gap at the
  weekend.
- A change to the staleness requires a check of all windows, thresholds and
  the schedule.
- A view in `soda_dataset` and its contract in `flex-bigquery-soda` must
  match. A change to a view can break a check.
- The local contracts in `flex-bigquery-soda` must mirror the production
  contracts.
- `flex-bigquery-terraform` pins the module with a `ref` tag. Change the
  module first, create a tag, and then update `ref`.

## Useful examples

[Install meta](https://github.com/gitkb/meta#installation) first.

Clone the workspace and its child repositories:

```sh
git clone https://github.com/nilsjorgen/flex-bigquery-meta.git
cd flex-bigquery-meta
meta git update
```

Check Git status across the repositories:

```sh
meta git status
```

Show the latest commit in each repository:

```sh
meta exec -- git log -1 --oneline
```

## Making changes

Read [AGENTS.md](AGENTS.md) and the child repository's `AGENTS.md` before you make
changes. Run individual Git commands from the child repository folder.
Keep each commit in one repository.

For module changes, create a new module tag before you update the pinned `ref`
in `flex-bigquery-terraform`. When you change a view in `soda_dataset`, update
the contracts in `flex-bigquery-soda`.

## Glossary

- **Staleness**: The maximum age of the data in a streamed table
  (`max_staleness`). Datastream sets it from `bigquery_table_freshness`.
- **Streamed table**: A `public_*` table in a `*_datastream` dataset.
- **Reconciliation view**: A view in `soda_dataset` that compares two sources.
  A source is Cloud SQL or a streamed table. Its name ends with `_avstemming`.
- **Cutoff**: The end of a reconciliation window. Rows newer than the cutoff
  are not compared.
- **Datamarkedsplassen**: Nav's internal data catalogue.
