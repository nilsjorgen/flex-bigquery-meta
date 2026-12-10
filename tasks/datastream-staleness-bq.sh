#!/usr/bin/env bash
# Datastream staleness: commands for steps 7 and 9 to 11 in tasks/datastream-staleness.md.
# Do not commit this file. The developer runs the commands, one section at a time.

# --- Step 7: Verify the streams ---------------------------------------------------------------
# Expected result: state RUNNING and dataFreshness 21600s for all streams.

for project in flex-prod-af40 flex-dev-2b16; do
  echo "== ${project}"
  gcloud datastream streams list \
    --project="${project}" \
    --location=europe-north1 \
    --format="table(name.basename(),state,destinationConfig.bigqueryDestinationConfig.dataFreshness)"
done

# --- Step 9: Read the current table staleness -------------------------------------------------
# Expected result: All tables show INTERVAL 1 HOUR (shown as INTERVAL "1" HOUR or 0-0 0 1:0:0).
# An empty max_staleness means that the table has no staleness.

for project in flex-prod-af40 flex-dev-2b16; do
  echo "== ${project}"
  bq query --project_id="${project}" --use_legacy_sql=false --format=pretty "
    SELECT t.table_schema, t.table_name, o.option_value AS max_staleness
    FROM \`${project}.region-europe-north1.INFORMATION_SCHEMA.TABLES\` t
    LEFT JOIN \`${project}.region-europe-north1.INFORMATION_SCHEMA.TABLE_OPTIONS\` o
      ON o.table_schema = t.table_schema
     AND o.table_name = t.table_name
     AND o.option_name = 'max_staleness'
    WHERE t.table_type = 'BASE TABLE'
      AND ENDS_WITH(t.table_schema, '_datastream')
    ORDER BY t.table_schema, t.table_name"
done

# --- Step 10: Change the staleness ------------------------------------------------------------
# Step 9 output: all 43 prod tables and all 5 dev tables had max_staleness 0-0 0 1:0:0 (1 hour).
# The commands are not atomic. If one fails, correct the error and run it again.

# flex-prod-af40
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.arkivering_oppgave_datastream.public_innsending` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.arkivering_oppgave_datastream.public_medlemskap_vurdering` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.arkivering_oppgave_datastream.public_oppgaver_for_tilbakedaterte` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.arkivering_oppgave_datastream.public_oppgavestyring` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.flex_sykmeldinger_backend_datastream.public_arbeidsforhold` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.flex_sykmeldinger_backend_datastream.public_narmeste_leder` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.flex_sykmeldinger_backend_datastream.public_opt_in` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.flex_sykmeldinger_backend_datastream.public_outbox` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.flex_sykmeldinger_backend_datastream.public_sykmelding` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.flex_sykmeldinger_backend_datastream.public_sykmeldinghendelse` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.flexjar_datastream.public_feedback` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.inntektsmelding_status_datastream.public_forelagte_opplysninger_ainntekt` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.inntektsmelding_status_datastream.public_inntektsmelding` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.inntektsmelding_status_datastream.public_organisasjon` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.inntektsmelding_status_datastream.public_sykepengesoknad` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.inntektsmelding_status_datastream.public_vedtaksperiode_behandling` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.inntektsmelding_status_datastream.public_vedtaksperiode_behandling_status_v2` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.inntektsmelding_status_datastream.public_vedtaksperiode_behandling_sykepengesoknad` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.spinnsyn_arkivering_datastream.public_arkivert_vedtak` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.spinnsyn_datastream.public_annullering` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.spinnsyn_datastream.public_done_vedtak` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.spinnsyn_datastream.public_organisasjon` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.spinnsyn_datastream.public_temp_utbetalinger_migrering` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.spinnsyn_datastream.public_utbetaling` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.spinnsyn_datastream.public_vedtak_v2` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.sykepengesoknad_datastream.public_aktivering_retry_count` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.sykepengesoknad_datastream.public_dodsmelding` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.sykepengesoknad_datastream.public_forskuttering` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.sykepengesoknad_datastream.public_frisk_til_arbeid_vedtak` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.sykepengesoknad_datastream.public_fta_peek` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.sykepengesoknad_datastream.public_klipp_metrikk` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.sykepengesoknad_datastream.public_klippet_sykepengesoknad` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.sykepengesoknad_datastream.public_medlemskap_vurdering` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.sykepengesoknad_datastream.public_outbox` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.sykepengesoknad_datastream.public_redusert_venteperiode` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.sykepengesoknad_datastream.public_soknadperiode` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.sykepengesoknad_datastream.public_sporsmal` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.sykepengesoknad_datastream.public_svar` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.sykepengesoknad_datastream.public_sykepengesoknad` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.sykepengesoknad_datastream.public_vedtaksperiode_behandling` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.sykepengesoknad_datastream.public_vedtaksperiode_behandling_status` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.sykepengesoknad_datastream.public_vedtaksperiode_behandling_sykepengesoknad` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.sykepengesoknad_datastream.public_yrkesskade_sykmelding` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'

# flex-dev-2b16
bq query --project_id=flex-dev-2b16 --use_legacy_sql=false 'ALTER TABLE `flex-dev-2b16.spinnsyn_arkivering_datastream.public_arkivert_vedtak` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-dev-2b16 --use_legacy_sql=false 'ALTER TABLE `flex-dev-2b16.spinnsyn_datastream.public_done_vedtak` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-dev-2b16 --use_legacy_sql=false 'ALTER TABLE `flex-dev-2b16.spinnsyn_datastream.public_organisasjon` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-dev-2b16 --use_legacy_sql=false 'ALTER TABLE `flex-dev-2b16.spinnsyn_datastream.public_utbetaling` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'
bq query --project_id=flex-dev-2b16 --use_legacy_sql=false 'ALTER TABLE `flex-dev-2b16.spinnsyn_datastream.public_vedtak_v2` SET OPTIONS (max_staleness = INTERVAL 6 HOUR)'

# Rollback for flex-prod-af40 (the values from step 9):
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.arkivering_oppgave_datastream.public_innsending` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.arkivering_oppgave_datastream.public_medlemskap_vurdering` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.arkivering_oppgave_datastream.public_oppgaver_for_tilbakedaterte` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.arkivering_oppgave_datastream.public_oppgavestyring` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.flex_sykmeldinger_backend_datastream.public_arbeidsforhold` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.flex_sykmeldinger_backend_datastream.public_narmeste_leder` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.flex_sykmeldinger_backend_datastream.public_opt_in` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.flex_sykmeldinger_backend_datastream.public_outbox` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.flex_sykmeldinger_backend_datastream.public_sykmelding` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.flex_sykmeldinger_backend_datastream.public_sykmeldinghendelse` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.flexjar_datastream.public_feedback` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.inntektsmelding_status_datastream.public_forelagte_opplysninger_ainntekt` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.inntektsmelding_status_datastream.public_inntektsmelding` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.inntektsmelding_status_datastream.public_organisasjon` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.inntektsmelding_status_datastream.public_sykepengesoknad` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.inntektsmelding_status_datastream.public_vedtaksperiode_behandling` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.inntektsmelding_status_datastream.public_vedtaksperiode_behandling_status_v2` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.inntektsmelding_status_datastream.public_vedtaksperiode_behandling_sykepengesoknad` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.spinnsyn_arkivering_datastream.public_arkivert_vedtak` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.spinnsyn_datastream.public_annullering` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.spinnsyn_datastream.public_done_vedtak` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.spinnsyn_datastream.public_organisasjon` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.spinnsyn_datastream.public_temp_utbetalinger_migrering` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.spinnsyn_datastream.public_utbetaling` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.spinnsyn_datastream.public_vedtak_v2` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.sykepengesoknad_datastream.public_aktivering_retry_count` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.sykepengesoknad_datastream.public_dodsmelding` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.sykepengesoknad_datastream.public_forskuttering` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.sykepengesoknad_datastream.public_frisk_til_arbeid_vedtak` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.sykepengesoknad_datastream.public_fta_peek` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.sykepengesoknad_datastream.public_klipp_metrikk` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.sykepengesoknad_datastream.public_klippet_sykepengesoknad` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.sykepengesoknad_datastream.public_medlemskap_vurdering` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.sykepengesoknad_datastream.public_outbox` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.sykepengesoknad_datastream.public_redusert_venteperiode` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.sykepengesoknad_datastream.public_soknadperiode` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.sykepengesoknad_datastream.public_sporsmal` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.sykepengesoknad_datastream.public_svar` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.sykepengesoknad_datastream.public_sykepengesoknad` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.sykepengesoknad_datastream.public_vedtaksperiode_behandling` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.sykepengesoknad_datastream.public_vedtaksperiode_behandling_status` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.sykepengesoknad_datastream.public_vedtaksperiode_behandling_sykepengesoknad` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-prod-af40 --use_legacy_sql=false 'ALTER TABLE `flex-prod-af40.sykepengesoknad_datastream.public_yrkesskade_sykmelding` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'

# Rollback for flex-dev-2b16 (the values from step 9):
# bq query --project_id=flex-dev-2b16 --use_legacy_sql=false 'ALTER TABLE `flex-dev-2b16.spinnsyn_arkivering_datastream.public_arkivert_vedtak` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-dev-2b16 --use_legacy_sql=false 'ALTER TABLE `flex-dev-2b16.spinnsyn_datastream.public_done_vedtak` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-dev-2b16 --use_legacy_sql=false 'ALTER TABLE `flex-dev-2b16.spinnsyn_datastream.public_organisasjon` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-dev-2b16 --use_legacy_sql=false 'ALTER TABLE `flex-dev-2b16.spinnsyn_datastream.public_utbetaling` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'
# bq query --project_id=flex-dev-2b16 --use_legacy_sql=false 'ALTER TABLE `flex-dev-2b16.spinnsyn_datastream.public_vedtak_v2` SET OPTIONS (max_staleness = INTERVAL 1 HOUR)'

# --- Step 11: Verify --------------------------------------------------------------------------
# Run the step 9 commands again. Expected result: All tables show INTERVAL 6 HOUR.
