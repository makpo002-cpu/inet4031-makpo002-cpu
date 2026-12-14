# Rebuild Gaps and Environment Limitations

**Assessment date:** November 22, 2026

## 1. Environment Difference

The original lab instructions specify an Ubuntu-based local VM
and k3s environment. This project was implemented on an Intel
Mac using Docker Desktop Kubernetes.

The implementation is a local platform adaptation. It does not
claim that the Ubuntu VM or k3s environment was provisioned.

## 2. NetworkPolicy Enforcement

The local Kubernetes networking plugin was identified as
kindnet. During testing, authorized and unauthorized
connectivity tests did not establish the expected allow/block
behavior.

The NetworkPolicy object exists, but enforcement remains
UNVERIFIED. A Kubernetes environment with confirmed
NetworkPolicy support is needed to complete this test.

## 3. Fixed Image Deployment

The Flask image was rebuilt and scanned as:

`week-4-web:capstone-fixed`

The scan reduced HIGH findings from 51 to 50 and removed the
identified fixable zlib finding.

The fixed image was not deployed to the running Kubernetes
web workload during this assessment. The deployment still
uses its existing image configuration.

A follow-up deployment and rollout verification are required.

## 4. Remaining Image Vulnerabilities

The follow-up Trivy scan reported 50 HIGH findings and zero
CRITICAL findings.

These findings require continued dependency and base-image
review. The one remediated vulnerability does not establish
that the image is fully secure.

## 5. Kubernetes Workload Recommendations

kube-score identified additional recommendations, including:

- Readiness probes.
- Ephemeral storage requests and limits.
- More restrictive database and exporter security contexts.
- Explicit image pull policies.
- Replacement of mutable image tags.

Database identity changes require validation against
persistent-volume permissions before implementation.

## 6. Terraform Scan Limitation

The Terraform scan was performed without exposing or supplying
the local Terraform variable values. Trivy reported that
variable values were unavailable.

The result should therefore be interpreted as a configuration
review with that limitation, not a complete evaluation of
all runtime variable values.

## 7. Rebuild Validation Still Needed

Before claiming full environment equivalence, a future rebuild
should:

1. Provision the required Ubuntu/k3s environment or obtain
   instructor approval for the Docker Desktop adaptation.
2. Confirm that the selected CNI enforces Kubernetes
   NetworkPolicies.
3. Repeat authorized and unauthorized database connectivity
   tests.
4. Deploy the fixed Flask image using an immutable tag.
5. Verify the resulting deployment and application health.
6. Review and remediate remaining HIGH image findings.
7. Address applicable kube-score workload recommendations.
8. Rerun the complete security evidence script.

## 8. Governance Decision

These gaps are documented as outstanding risks rather than
reported as completed controls.

The Platform Team should own technical remediation and
retesting. The Compliance Officer should review the
environment deviation and evidence limitations. The CTO
should approve any residual risk that remains after review.
