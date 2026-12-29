# Governance design

## Objective

Provide a governed analytics boundary for enterprise AI productivity reporting while limiting exposure of employee-level telemetry and commercially sensitive costs. The project uses synthetic data, but the design anticipates privacy and access needs in a real enterprise.

## Demonstrated foundations

| Capability | Reported result | Implementation boundary |
| --- | --- | --- |
| Unity Catalog catalog and schemas | Required schemas inspection PASS; governance schema created | Catalog organization |
| Classification registry | 16 rules | Metadata/design registry; not automatic access enforcement |
| Access policy matrix | 28 rules | Intended role-to-access mappings, not verified grants |
| Approved business views | 8 created | Explicit consumption projections |
| Governance validation | 16/16 PASS; audit records 16 | Structural and demonstration checks |
| Native Unity Catalog tags | APPLIED | Isolated security demonstration |
| Native column masking | PASS | Isolated demo, fixed masking policy |
| Native row filtering | PASS | Isolated demo, fixed department-filter policy |
| Privilege inspection | PASS; 0 visible explicit grants | Inspection succeeded; does not prove least-privilege enforcement |
| Multi-user RBAC | NOT VERIFIED | Actual access across distinct users/groups was not tested |
| Identity-aware policies | NOT IMPLEMENTED | Dynamic user/group-based enforcement remains planned |

Existing business tables were unchanged by the native security demonstration. Native masking and row filtering were proven on an isolated demonstration table, not across the production-style Gold or analytics tables.

## Schema boundaries

| Schema | Intended access boundary |
| --- | --- |
| raw | Controlled landing and generation area; data engineering only |
| bronze | Raw ingested data and technical metadata |
| silver | Validated records and business identifiers |
| gold | Curated dimensional model; limited engineering and authorized analysts |
| analytics | dbt staging views and business marts |
| governance | Approved consumption views, policy metadata and security demonstration |
| audit | Quality and pipeline evidence; restricted operational access |

## Approved consumer views

Location: `ai_productivity.governance`.

- `v_approved_ai_adoption_monthly`
- `v_approved_tool_engagement_monthly`
- `v_approved_license_utilization_monthly`
- `v_approved_ai_cost_monthly`
- `v_approved_productivity_monthly`
- `v_approved_ai_roi_monthly`
- `v_approved_business_outcomes_monthly`
- `v_approved_executive_summary_monthly`

These views establish the intended reporting interface and explicitly restrict exposed columns. Tests checked sensitive-column exposure and minimum-cohort thresholds for selected adoption, productivity, engagement and outcome outputs. The configured demonstration threshold was 10. Such thresholds are useful safeguards but are not formal anonymity, differential privacy, or a substitute for authorization.

## Proposed access model (design only)

The implemented policy matrix expresses least-privilege intent. The following role grouping summarizes a recommended access model, not actual workspace groups or deployed grants.

| Role | Intended access | Restrictions |
| --- | --- | --- |
| Platform administrator / data engineer | Build and maintain pipelines, schemas and audit data | Access only to necessary objects; separate deployment identity |
| Analytics engineer | Read required Gold sources; build analytics models | No unrestricted raw or sensitive employee data |
| Executive viewer | Read approved executive and aggregate views | No employee-level data |
| Department leader | Approved department-level aggregate outputs | Identity-aware department restrictions required |
| Finance analyst | Approved cost, utilization and modeled ROI outputs | Restrict employee-level telemetry; cost access only as needed |
| Governance / audit reviewer | Classification, policies and quality evidence | Avoid unnecessary raw data access |

## Security validation and gaps

The 16 governance checks covered eight approved views, sensitive-column exposure, masking and row-filter demonstrations, four cohort-threshold checks and least-privilege policy design. These checks passed. The separate native security summary showed tags applied, native masks and filters passed, privilege inspection passed and existing business tables unchanged.

A fixed department example does not demonstrate that two users from different departments see different rows. Empty visible explicit grants do not prove that no privileges exist or that effective access is denied; ownership and inherited privileges may be relevant.

## Production-style next steps

- Create real groups and service principals; define identity and entitlement ownership.
- Apply only required privileges on catalogs, schemas, tables and approved views. Verify effective inherited privileges.
- Replace fixed demonstrations with identity-aware controls and test as separate authorized and unauthorized identities.
- Test cross-department access, direct access to underlying tables, export permissions and privilege escalation paths.
- Define retention, data lineage ownership, access review, incident response and change approval.
- Avoid embedding access tokens or workspace credentials in notebooks, profiles, docs, screenshots or Git history.
- Treat future dashboard/Genie access as a separate consumer access boundary; validate it with the same identities.

No assertion of regulatory compliance, production security certification or real employee-data protection is made.
