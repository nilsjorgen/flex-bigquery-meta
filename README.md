# flex-bigquery-meta

This meta-repository groups independent Git repositories for the Flex BigQuery
pipeline. [meta](https://github.com/gitkb/meta) manages the child repositories
listed in [`.meta.yaml`](.meta.yaml).

## Repositories

| Repository | Purpose |
| --- | --- |
| [terraform-google-bigquery-datastream](https://github.com/navikt/terraform-google-bigquery-datastream) | Terraform module for one Cloud SQL (PostgreSQL) to BigQuery Datastream pipeline. |
| [flex-bigquery-terraform](https://github.com/navikt/flex-bigquery-terraform) | Uses a tagged module version and creates BigQuery datasets and views. |
| [flex-bigquery-soda](https://github.com/navikt/flex-bigquery-soda) | Runs Soda checks on views in `soda_dataset`. |

`documentation/` and `tasks/` belong to this repository, not to child repositories.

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
