# AGENTS.md

This workspace is a meta-repository. It contains independent Git repositories
that [meta](https://github.com/gitkb/meta) manages.

## Project structure

These folders are part of the meta-repository. They are not child
repositories:

- `documentation/`: Documentation and language instructions.
- `tasks/`: Task plans and issues for the project.

All other folders are child repositories. The meta-repository manages them.
Before you work in a child repository, read its `AGENTS.md` file.
Instructions in a child repository have priority over this file in that
repository.

## How the repositories relate

1. `terraform-google-bigquery-datastream` is a Terraform module. It creates one
   Datastream pipeline from Cloud SQL (PostgreSQL) to BigQuery.
2. `flex-bigquery-terraform` uses the module through a pinned `ref` tag. It also
   creates BigQuery datasets and views.
3. `flex-bigquery-soda` runs Soda checks on the streamed tables and on the views
   in `soda_dataset`.

## Architecture and dataflow

`README.md` describes the responsibilities, the dataflow, the staleness and the
invariants. Read it before a change that affects the architecture or the
dataflow. Examples are a change to the staleness, a stream, a time window, a
freshness threshold or the Soda schedule. A change that breaks an invariant
gives false alerts or hides errors.

## Cross-repository changes

- Keep each Git commit in one repository.
- Make changes in dependency order. For a module change, follow these steps:
  1. Change `terraform-google-bigquery-datastream`.
  2. Create a new tag in that repository.
  3. Update `ref` in `flex-bigquery-terraform`.
- When you change a view in `soda_dataset`, update the contracts in
  `flex-bigquery-soda`. A changed view can break a check.
- Run Git commands from the child repository folder, not from the workspace
  folder.

## Workflow

- Do not create or switch branches or worktrees, or create commits, unless the
  user explicitly requests it.
- When the user asks for a commit, use the `commit` skill. It is in
  `.github/skills/commit` in the meta-repository.
- Do not push commits to the remote repository unless the user asks for it.

## Writing style

Follow `documentation/writing-style.md` for all documentation, instructions
and explanations.
