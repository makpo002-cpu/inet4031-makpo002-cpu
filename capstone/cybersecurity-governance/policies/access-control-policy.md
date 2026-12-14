# Harborlight Access Control Policy

**Owner:** Elena Brandt, Compliance Officer  
**Approval authority:** Marcus Reyes, CTO  
**Review frequency:** Quarterly and after significant system changes

## 1. Purpose

This policy establishes requirements for controlling access to Harborlight systems, applications, Kubernetes resources, and infrastructure.

## 2. Policy requirements

- Access must be granted according to least-privilege principles.
- Every workload must use an appropriately scoped service account.
- Shared administrative credentials are prohibited.
- Permissions must be granted only when required for assigned responsibilities.
- Kubernetes RBAC permissions must be reviewed periodically.
- Access to secrets, infrastructure state, and deployment credentials must be restricted.
- Privileged access must require documented authorization.
- Access must be removed promptly when no longer needed.

## 3. Technical controls

- Use Kubernetes Role and RoleBinding resources for namespace-scoped permissions where possible.
- Use ClusterRole and ClusterRoleBinding only when cluster-wide access is necessary.
- Validate permissions with `kubectl auth can-i`.
- Restrict sensitive local files using owner-only permissions where appropriate.
- Require pull-request review for changes affecting access control.

## 4. Monitoring and enforcement

The Platform Team Lead coordinates access reviews and remediation. The Compliance Officer reviews evidence and exceptions. Unauthorized access attempts and permission changes must be investigated.

## 5. Exceptions

Exceptions require documented business justification, an assigned owner, compensating controls, and approval from the CTO.
