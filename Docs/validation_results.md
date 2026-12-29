# Validation results

**Evidence basis:** implementation outputs supplied in the project conversation, dated December 29, 2026. These are reported execution results, not an independent rerun of the notebooks or dbt models.

## End-to-end run summary

| Layer | Verified scope | Result |
| --- | --- | --- |
| Source generation | 8 datasets; 1,069,737 rows | PASS |
| Bronze | 8 datasets; 1,069,737 rows | PASS |
| Silver | 8 datasets; 1,069,737 rows | PASS |
| Gold | 9 tables; 1,070,102 rows | PASS |
| dbt | 14 models, 53 tests; 67 build tasks | PASS |
| Governance foundation | 16 validation checks | PASS |
| Native security demonstration | Tags, fixed mask/filter, privilege inspection | PASS within demonstration |
| Dashboard | Draft pages created | PARTIAL |
| Multi-user enforcement / automated operations | Not verified | NOT COMPLETE |

The extra Gold rows compared with Silver arise from the additional calendar dimension (365 rows); the rest of the fact/dimension counts reconcile to the source entities.

## Bronze and Silver record reconciliation

| Dataset | Expected | Bronze | Silver | Silver quarantine | Result |
| --- | ---: | ---: | ---: | ---: | --- |
| departments | 12 | 12 | 12 | 0 | PASS |
| employees | 5,000 | 5,000 | 5,000 | 0 | PASS |
| ai_tools | 5 | 5 | 5 | 0 | PASS |
| license_assignments | 12,000 | 12,000 | 12,000 | 0 | PASS |
| ai_usage_events | 1,000,000 | 1,000,000 | 1,000,000 | 0 | PASS |
| billing | 720 | 720 | 720 | 0 | PASS |
| productivity_feedback | 50,000 | 50,000 | 50,000 | 0 | PASS |
| business_outcomes | 2,000 | 2,000 | 2,000 | 0 | PASS |
| **Total** | **1,069,737** | **1,069,737** | **1,069,737** | **0** | **PASS** |

Source path for billing is `billing_records/`. An initial ingestion attempt against `billing/` failed because the configured path was empty; the source path was corrected and subsequent reconciliation passed.

### Usage-event profile

| Check | Observed value |
| --- | ---: |
| Total records | 1,000,000 |
| Unique event IDs | 1,000,000 |
| Distinct users | 4,627 |
| Distinct tools | 5 |
| Distinct departments | 12 |
| Earliest / latest event date | 2026-01-01 / 2026-12-31 |
| Min / max duration (seconds) | 5 / 304 |
| Null event IDs | 0 |
| Null user IDs | 0 |
| Rescued records | 0 |
| Quarantined event records | 0 |

### Silver integrity checks

All 15 relationship checks returned zero orphan violations:

| Child dataset | Checked parent relationships |
| --- | --- |
| employees | departments |
| license_assignments | employees, departments, ai_tools |
| ai_usage_events | employees, departments, ai_tools, license_assignments |
| billing | departments, ai_tools |
| productivity_feedback | ai_usage_events, employees, departments, ai_tools |
| business_outcomes | departments |

All four composite checks returned zero consistency violations:

- license_employee_consistency
- event_employee_consistency
- event_license_consistency
- feedback_event_consistency

Silver audit output: eight dataset audit records, 28 quality-check audit records and one pipeline-run audit record; audit logging and Silver quality gate both PASS. The 28 audit records are not an additional 28 checks beyond the detailed controls above. Silver MERGE completed successfully. Repeated-execution idempotency under new input or partial failure was not independently demonstrated here.

## Gold model reconciliation

| Table | Records | Status |
| --- | ---: | --- |
| dim_date | 365 | PASS |
| dim_department | 12 | PASS |
| dim_employee | 5,000 | PASS |
| dim_ai_tool | 5 | PASS |
| dim_license | 12,000 | PASS |
| fact_ai_usage | 1,000,000 | PASS |
| fact_ai_billing | 720 | PASS |
| fact_productivity | 50,000 | PASS |
| fact_business_outcomes | 2,000 | PASS |
| **Total** | **1,070,102** | **PASS** |

Dimensions: 17,382; facts: 1,052,720.

Gold relationship checks (19/19 PASS; zero orphans):

| Child table | Checked parents |
| --- | --- |
| dim_employee | dim_department |
| dim_license | dim_employee, dim_department, dim_ai_tool |
| fact_ai_usage | dim_employee, dim_license, dim_department, dim_ai_tool, dim_date |
| fact_ai_billing | dim_department, dim_ai_tool, dim_date |
| fact_productivity | dim_employee, dim_department, dim_ai_tool, dim_date, fact_ai_usage |
| fact_business_outcomes | dim_department, dim_date |

Gold audit output: nine processing audit records, 27 quality audit records and one pipeline-run audit record. Relationship validation, Gold quality gate and audit logging: PASS. Final verification confirmed all nine tables passed, including after an apparent interruption of the initial output display.

## dbt execution

| Item | Result |
| --- | --- |
| dbt Core | 1.12.8 |
| dbt-databricks | 1.13.2 |
| Source declarations | 9 |
| Staging models | 6 |
| Business marts | 8 |
| Total models | 14 |
| Data tests | 53 (including 8 custom SQL tests) |
| Final build | PASS=67 WARN=0 ERROR=0 SKIP=0 NO-OP=0 REUSED=0 TOTAL=67 |
| Model access / quality gate | 14/14 PASS |
| Executive summary | 12 records, 12 distinct months |
| First / last executive month | 2026-01-01 / 2026-12-01 |

The original failed attempt reported a read-only session and later an authentication error. After connection/access issues were addressed, the single staging-model retry passed followed by the full 67-task successful build. dbt documentation/lineage was inspected during implementation.

### Custom SQL test categories

Adoption rate range, license reconciliation, productivity calculation, billing amount, minimum cohort size, usage reconciliation, modeled ROI and monthly mart grain. The remaining data tests include model/schema validations defined in the project. The successful build is evidence of passing test execution, not proof of complete coverage of every future scenario.

## Governance

| Check | Result |
| --- | --- |
| Required schemas and inventory | PASS |
| Classification registry | 16 rules |
| Access policy matrix | 28 rules |
| Approved business views | 8 created |
| Governance validation | 16 passed; 0 failed |
| Governance audit records | 16; audit validation PASS |
| Native tags | APPLIED |
| Native column mask / row filter | PASS on isolated demo |
| Privilege inspection | PASS; no visible explicit grants |
| Multi-user RBAC | NOT VERIFIED |
| Identity-aware security | NOT IMPLEMENTED |

Governance foundation and native demonstration results are separate. The former is not proof of full security enforcement.

## Open validation work

- Verify reproducibility in a fresh workspace with reviewed notebook cell order.
- Test repeated ingestion and MERGE, late arrivals, schema drift, duplicates, quarantine and retry/restart behavior using controlled inputs.
- Validate file completeness and reconciliation under partial failures; audit writes and table writes are separate operations.
- Test concurrent and incremental runs and proper version/snapshot consistency across layers.
- Verify dashboard output against the approved marts and document export.
- Test underlying-table denial and identity-aware access with independent identities.
- Establish operational SLAs, freshness monitoring, alerts and CI/CD test gates.
- Scan the existing repository and Git history for secrets, embedded outputs and personal identifiers before publication.

This evidence is for a medium-scale synthetic portfolio project. It does not establish production availability, throughput benchmarks or data-security compliance.
