# Business metrics and interpretation

## Metric contract

The annual figures below are the values reported by the successful Gold pipeline for the synthetic 2026 reporting period. Monthly marts provide a separate reporting grain; summing monthly distinct populations does not reproduce annual distinct counts.

| KPI | Definition / calculation | Verified annual value |
| --- | --- | ---: |
| Eligible employees | Employees meeting implemented eligibility criteria | 4,836 |
| Active AI users | Distinct users in AI usage events | 4,627 |
| AI adoption rate | Active users / eligible employees × 100 | 95.68% |
| Total AI events | Count of event records | 1,000,000 |
| Successful events | Count with success status | 960,182 |
| Failed events | Count with failed status | 39,818 |
| AI success rate | Successful events / total events × 100 | 96.02% |
| Assigned licenses | Count of assigned license records | 12,000 |
| Used licenses | Distinct assigned licenses appearing in usage | 9,348 |
| Unused licenses | Assigned minus used licenses | 2,652 |
| License utilization rate | Used / assigned licenses × 100 | 77.90% |
| Total AI expenditure | Sum of USD billing amounts | $4,993,164 |
| Estimated unused license cost | Modeled annual cost of unused license assignments, using license prices | $1,096,188 |
| Validated feedback records | Count of records with validated evidence | 39,925 |
| Estimated hours saved | Sum of validated feedback time savings converted to hours | 13,376.93 hours |
| Productivity improvement | Weighted time reduction: total time saved / total baseline time × 100 in validated evidence | 28.14% |
| Modeled productivity value | Estimated monetary value associated with validated time savings | $1,007,045.82 |
| Modeled ROI | (Modeled productivity value − total AI expenditure) / total AI expenditure × 100 | -79.83% |

Ratios are displayed rounded to two decimal places. The exact employee eligibility filter, pricing assumptions and value-conversion assumptions should be taken from the existing implementation; no additional rate is asserted here.

## Reconciliations

- Events: 960,182 + 39,818 = 1,000,000.
- Licenses: 9,348 + 2,652 = 12,000.
- License utilization: 9,348 / 12,000 = 77.9%.
- Adoption: 4,627 / 4,836 ≈ 95.68%.
- Evidence volume relative to usage: 39,925 feedback records / 1,000,000 events = 3.9925%. This is a record-to-event ratio, not a verified distinct-event coverage rate.
- Modeled ROI: ($1,007,045.82 − $4,993,164) / $4,993,164 ≈ -79.83%.

## Business interpretation

The synthetic dataset suggests wide adoption and reliable usage. There is a modeled license-efficiency opportunity of 2,652 unused assignments. The annual unused license cost is an estimate, not a verified recoverable amount: contractual commitments, possible seasonal usage and actual license removability would need review.

Productivity improvement and hours saved describe only validated feedback, not the entire workforce. The negative ROI compares partial measured evidence against total annual spending. It should be labeled **partial-evidence modeled ROI**, not used as a conclusion that AI failed to deliver enterprise value. Productivity value is not automatically a reduction in payroll or cash expenditure.

Business outcome records provide related observations but do not establish that AI caused the changes. Interpret them by workflow, unit, period and measurement type.

## Reporting rules

1. Annual adoption and utilization use annual distinct user/license populations. Recalculate when the period or cohort changes.
2. Keep the eligibility definition and denominator consistent when comparing departments or periods.
3. Report rates with their denominator and return a defined null/unknown outcome when no denominator exists.
4. Avoid adding monthly distinct populations or treating summed billed license quantities as annual distinct assignments.
5. Use observed billing currency; this project reports the USD model. Do not combine unconverted amounts.
6. Aggregate baseline and saved minutes before computing weighted productivity improvement.
7. Keep feedback evidence, modeled value and actual financial results separate.
8. Honor the approved-view cohort controls for consumer reporting; do not imply that cohort filtering alone ensures anonymity.

## Dashboard scope

The drafted Executive Overview and AI Adoption & Engagement pages were created during the project. Dashboard presentation, complete reconciliation and portable exports remain deferred. The documented annual KPIs come from Gold execution, not from independently verified dashboard screenshots.
