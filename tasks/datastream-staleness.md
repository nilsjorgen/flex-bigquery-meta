# Set Datastream staleness to 6 hours

## Problem

All Datastream streams in `flex-bigquery-terraform` use the module default `bigquery_table_freshness = "3600s"`.
The streamed BigQuery tables have `max_staleness = INTERVAL 1 HOUR`. One hour staleness costs more than the team needs.
The views in `soda_dataset` and the Soda contracts assume one hour staleness. With more staleness, they give false
alerts. The meta-repository has no document that describes the architecture and the dataflow between the child
repositories.

## Goal

- All streams in `prod/` and `dev/` have `dataFreshness` `21600s` (6 hours).
- All existing base tables in the `*_datastream` datasets in `flex-prod-af40` and `flex-dev-2b16` have
  `max_staleness = INTERVAL 6 HOUR`.
- A new stream in `flex-bigquery-terraform` gets 6 hours staleness without a change to the module call.
- The module default in `terraform-google-bigquery-datastream` stays `3600s`.
- The Soda checks give no false alerts because of the 6 hours staleness.
- Soda checks every reconciliation time window at least one time. No window has a gap.
- `README.md` in the meta-repository describes the architecture, the responsibilities and the dataflow of the child
  repositories.
- `AGENTS.md` in the meta-repository tells agents to read `README.md` before a change to the architecture or the
  dataflow.

## Scope

- In scope: The `locals` block and all module calls in `prod/datastreams.tf` and `dev/datastreams.tf`.
- In scope: The views in `prod/soda-dataset.tf` that have a time window.
- In scope: The contracts in `nais/soda-checks-prod.yaml` and `local/soda-checks/`, and the schedule in `nais/prod.yaml`.
- In scope: The staleness text in `README.md` and `AGENTS.md` in `flex-bigquery-terraform` and `flex-bigquery-soda`.
- In scope: `README.md`, `AGENTS.md` and `.github/skills/create-task/SKILL.md` in the meta-repository.
- In scope: The `bq` command file `tasks/datastream-staleness-bq.sh`. The agent writes it. The developer runs it.
- Out of scope: The default value and the description of `bigquery_table_freshness` in
  `terraform-google-bigquery-datastream`. Other users of the module must keep the old behaviour.
- Out of scope: The module `ref` in `datastreams.tf`. `v1.0.10` already has the input `bigquery_table_freshness`.
- Out of scope: The views `arkivering_oppgave_venter_pa_bomlo`, `frisk_til_arbeid_vedtak_overlapp` and
  `frisk_til_arbeid_vedtak_arbeidssokerperiode`. They check only the current status, with no time window.
- Out of scope: The views `flex_inntektsmelding_status_forelagte_opplysninger_forsinket` and
  `sykepengesoknad_aktivering_forsinket`. They use thresholds of one day or more, so 6 hours delay has no effect.
- Out of scope: The views `sykmeldinghendelser_korrelerer_med_syfosmregister` and
  `sykepengesoknad_hag_soknadsperioder_view`. They have no Soda contract.
- Out of scope: The views in `flex_dataset`. Their users read data products, not alerts.

## Approach

Make the views and the contracts tolerant to 6 hours staleness first. Then change the staleness. The new views and
contracts also work with one hour staleness, so the merge order of the two child repositories is not important. The
stream setting applies only to tables that Datastream creates in the future. Thus `bq` commands change
`max_staleness` on the existing tables after the merge. The agent writes the commands to a file and shows them. The
developer runs them, because they change production. Terraform does not manage the streamed tables, so the commands
do not cause drift.

Use two rules for the time windows:

- A 2-hour cutoff is 1 hour staleness plus 1 hour margin. Replace the staleness: 6 + 1 = 7 hours.
- A window of 24 hours or more is a business rule without staleness. Keep it if the window minus 6 hours still
  detects the error. Add 6 hours only if it does not.

## Steps

1. In `flex-bigquery-terraform/prod/soda-dataset.tf`, change the cutoff from 2 to 7 hours in the six reconciliation
   views (`*_avstemming` with `EXTERNAL_QUERY`). Change both the PostgreSQL side and the BigQuery side.
2. In the same file, change the time window of `sendt_sykepengesoknad_arkivering_oppgave_avstemming` from
   `INTERVAL 2 HOUR` to `INTERVAL 7 HOUR`. Keep the windows of the other views. See the Notes for the reason.
3. In `prod/datastreams.tf` and `dev/datastreams.tf`, add `bigquery_table_freshness = "21600s"` to `locals`. Set
   `bigquery_table_freshness = local.bigquery_table_freshness` in all module calls.
4. In `flex-bigquery-soda`, update `nais/soda-checks-prod.yaml` and the same files in `local/soda-checks/`:
   - In the six `public_*` freshness contracts, keep `must_be_less_than: 24`. With 6 hours staleness, the check
     needs new data from 24 to 6 hours before the run. Change the name to "Det finnes data i X som ikke er streamet
     til BigQuery.", so that the name does not include the threshold. If a check gives false alerts on weekends,
     increase the threshold for that table.
   - In `README.md`, tell that staleness can cause false alerts, and when to increase the threshold.
5. In `nais/prod.yaml`, change `schedule` from `'00 4 * * 1-5'` to `'00 4 * * *'`. With a 7-hour cutoff and a two-day
   lookback, a weekday schedule leaves a gap from Thursday 21:00 to Saturday 00:00.
6. Validate the changes. Run `terraform fmt -check`, `validate` and `plan` in `prod/` and `dev/`. Run
   `make run-soda-checks` in `flex-bigquery-soda/local`. Expected result: The plan has only in-place updates of
   `data_freshness` on 7 streams in `prod/` and 2 streams in `dev/`. The 7 view updates from steps 1 and 2 are
   already applied on `main`, so they are not in the plan. The plan replaces or deletes no resource.
7. Merge the `flex-bigquery-terraform` change to `main`. Expected result: CI applies to `dev` and `prod`.
   `gcloud datastream streams describe` shows `state` `RUNNING` and `dataFreshness` `21600s` for all streams.
8. Merge the `flex-bigquery-soda` change to `main`. Expected result: The run-once job passes.
9. Write the read commands to `tasks/datastream-staleness-bq.sh`. Do not run them. Write one `bq query` command
   for each project, `flex-prod-af40` and `flex-dev-2b16`. The query joins `INFORMATION_SCHEMA.TABLES` with
   `INFORMATION_SCHEMA.TABLE_OPTIONS` in the project region. It shows `max_staleness` for all base tables in the
   `*_datastream` datasets. Show the commands to the developer. The developer runs them and gives the output to the
   agent. Expected result: All tables show `INTERVAL 1 HOUR`. If not, record the other values in the file, because
   the rollback needs them.
10. Add the change commands to `tasks/datastream-staleness-bq.sh`. Do not run them. Write one
    `ALTER TABLE ... SET OPTIONS (max_staleness = INTERVAL 6 HOUR)` for each table from the output of step 9. Use the
    full name `project.dataset.table`. Add the rollback commands with the values from step 9, as comments. Show the
    commands to the developer. The developer examines and runs them. Explicit table names let the developer examine
    each change before it runs.
11. Add the verify commands to `tasks/datastream-staleness-bq.sh`. Use the read commands from step 9. Show the
    commands to the developer. The developer runs them and gives the output to the agent. Expected result: All
    tables show `INTERVAL 6 HOUR`. The next scheduled Soda run has no new failed checks.
12. Update the  `README.md` in the meta-repository if necessary. Describe each child repository, its responsibility 
    and the dataflow from Cloud SQL through Datastream and BigQuery views to the Soda checks. 
    Include staleness and the invariants that a change can break. Keep it detailed but short.
13. Add a section to `AGENTS.md` in the meta-repository. Tell agents to read `README.md` before a change that affects
    the architecture or the dataflow.
14. In `.github/skills/create-task/SKILL.md`, replace the reference to `documentation/application-architecture.md`
    with `README.md`. The old file does not exist.

## Notes

- Step 2 keeps these windows, because the window minus 6 hours staleness still detects the error:
  - `spinnsyn_utbetaling_spinnsyn_arkivering_avstemming`: The window is from 24 hours to 14 days. 6 hours
    staleness does not move the start of the window enough to hide an error.
  - `frisk_til_arbeid_vedtak_ubehandlet`: 24 hours minus 6 hours staleness is enough to detect an error.
  - `forsinket_saksbehandling_varslinger_sendt_nylig`: 96 hours minus 6 hours staleness is enough.
  - `sykepengesoknad_vedtaksperiode_oppdatert_siste_dogn` and
    `innteksmelding_status_vedtaksperiode_oppdatert_siste_dogn`: 24 hours minus 6 hours staleness is enough.
  - The Soda contracts for these views keep their names, because the windows do not change.
- The `README.md` and `AGENTS.md` files in `flex-bigquery-terraform` and `flex-bigquery-soda` tell that the streamed
  tables have 6 hours staleness, and that the staleness limits the time windows. The developer requested this
  change together with step 2.
- Do not use the branch prefix `dev-` in `flex-bigquery-terraform` until step 6 passes. The prefix starts an apply to
  `dev`.
- Steps 9 to 11 must come after steps 7 and 8. Before that, the old views give false alerts with 6 hours staleness.
- The agent must not run the `bq` commands. The developer runs them and gives the output to the agent.
- The `ALTER TABLE` commands are not atomic. If one fails, correct the error and run it again. It is safe to set the
  same value two times.
- Do not commit `tasks/datastream-staleness-bq.sh`. Keep it until the task is done, because it has the rollback
  commands.
- To roll back, revert step 3 and merge it. Then run the rollback commands from step 10. Keep the view and contract
  changes, because they also work with one hour staleness.
- With the daily schedule, the job sends Slack messages also on weekends, because `NOTIFY_OK_SCAN_STATUS` is `true`.
- Keep each commit in one repository. Steps 1 to 3 are one commit in `flex-bigquery-terraform`. Steps 4 and 5 are one
  commit in `flex-bigquery-soda`. Steps 12 to 14 are one commit in the meta-repository.
- References: [Datastream staleness](https://docs.cloud.google.com/datastream/docs/configure-bigquery-destination#specify-staleness),
  [BigQuery CDC table staleness](https://docs.cloud.google.com/bigquery/docs/change-data-capture#manage_table_staleness).

## Progress

Replace ⬜ with ✅ when a step is done.

| Step | Task                                  | Status |
|------|---------------------------------------|--------|
| 1    | Widen reconciliation view cutoffs     | ✅     |
| 2    | Widen business view windows           | ✅     |
| 3    | Set staleness on the streams          | ✅     |
| 4    | Update the Soda contracts             | ✅     |
| 5    | Run Soda every day                    | ✅     |
| 6    | Validate the changes                  | ✅     |
| 7    | Merge and apply Terraform             | ⬜     |
| 8    | Merge and deploy Soda                 | ⬜     |
| 9    | Read current table staleness          | ⬜     |
| 10   | Change staleness on existing tables   | ⬜     |
| 11   | Verify production and dev             | ⬜     |
| 12   | Write the meta-repository README      | ⬜     |
| 13   | Refer to README in AGENTS.md          | ⬜     |
| 14   | Update the create-task skill          | ⬜     |
