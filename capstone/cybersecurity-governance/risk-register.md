# Harborlight Cybersecurity Risk Register

**Project:** Cybersecurity and Governance Capstone
**Assessment date:** December 13, 2026
**Environment:** Local Docker Desktop Kubernetes and OpenTofu

## Risk Scoring Methodology

Likelihood and impact are rated from 1 to 5.

- 1 = Very Low
- 2 = Low
- 3 = Moderate
- 4 = High
- 5 = Very High

**Risk Score = Likelihood × Impact**

| Score | Rating |
|---|---|
| 1–4 | Low |
| 5–9 | Moderate |
| 10–16 | High |
| 17–25 | Critical |

## Risk Register: Before and After Remediation

| ID | Risk | Initial Likelihood | Initial Impact | Initial Score | Initial Rating | Residual Likelihood | Residual Impact | Residual Score | Residual Rating | Owner | Treatment / Status |
|---|---|---:|---:|---:|---|---:|---:|---:|---|---|---|
| R-01 | Remaining HIGH vulnerabilities in the Flask container image may be exploited. | 4 | 4 | 16 | High | 4 | 4 | 16 | High | Sam Whitfield | Open: Continue updating base images and dependencies and rescan before deployment. |
| R-02 | Database and exporter containers have hardening gaps. | 3 | 4 | 12 | High | 3 | 4 | 12 | High | Platform Engineer 1 | Open: Review non-root execution, read-only filesystems, and resource limits. |
| R-03 | The web workload uses a mutable latest image tag. | 3 | 3 | 9 | Moderate | 3 | 3 | 9 | Moderate | Platform Engineer 2 | Open: Replace latest with a versioned or digest-pinned image. |
| R-04 | NetworkPolicy enforcement is unverified because kindnet does not demonstrate policy enforcement. | 4 | 5 | 20 | Critical | 4 | 5 | 20 | Critical | Sam Whitfield | Open: Test using a policy-capable CNI and repeat connectivity tests. |
| R-05 | Excessive application permissions could expose Kubernetes resources. | 2 | 4 | 8 | Moderate | 2 | 4 | 8 | Moderate | Elena Brandt | Monitored: Maintain least privilege and review service-account permissions. |
| R-06 | Improper handling of Terraform state or variable files could expose infrastructure secrets. | 3 | 5 | 15 | High | 2 | 5 | 10 | High | Sam Whitfield | Partially mitigated: Local file permissions and Git exclusions are configured. Review production state protection. |
| R-07 | A compromised or leaked application credential could allow unauthorized access. | 3 | 5 | 15 | High | 3 | 5 | 15 | High | Marcus Reyes | Open: Rotate credentials, securely store secrets, and scan repository history. |
| R-08 | Incomplete security automation could allow vulnerable changes to reach deployment. | 3 | 4 | 12 | High | 2 | 4 | 8 | Moderate | Marcus Reyes | Partially mitigated: Automated security scanning and evidence collection are implemented. Review deployment approval gates. |
| R-09 | Docker Desktop does not demonstrate the required Ubuntu/k3s rebuild environment. | 3 | 3 | 9 | Moderate | 3 | 3 | 9 | Moderate | Elena Brandt | Open: Document the deviation and complete an approved Ubuntu/k3s rebuild demonstration. |

**Important:** Residual scores are current estimated risk levels, not proof that remediation has been completed. Risks R-06 and R-08 have partial mitigations supported by existing project evidence. Other risks remain open or monitored.

## Governance and Review

- The CTO provides executive oversight and approves acceptance of high or critical risks.
- The Platform Team Lead coordinates remediation and technical evidence.
- The Compliance Officer reviews control evidence, accepted risks, and policy compliance.
- Platform engineers implement and test approved technical changes.

## Acceptance Criteria

Risks marked for mitigation remain open until remediation is implemented and verified. Accepted risks must have a documented reason, an accountable owner, and a review date. Critical risks require escalation to executive oversight.

## Assessment Limitations

The local Kubernetes NetworkPolicy object exists, but policy enforcement has not been demonstrated. The local environment uses kindnet. Connectivity tests did not establish that authorized traffic succeeds while unauthorized traffic is denied.

The container image scan reduced one fixable HIGH finding. Other HIGH findings remain and require ongoing review.

The local environment uses Docker Desktop Kubernetes rather than the Ubuntu/k3s environment described in the lab instructions. This limitation remains documented and requires an approved rebuild demonstration or instructor approval.
