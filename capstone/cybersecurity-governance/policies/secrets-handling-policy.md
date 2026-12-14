# Harborlight Secrets Handling Policy

**Owner:** Sam Whitfield, Platform Team Lead  
**Approval authority:** Marcus Reyes, CTO  
**Review frequency:** Quarterly and after any suspected credential exposure

## 1. Purpose

This policy protects passwords, API keys, database credentials, application signing keys, tokens, and other sensitive configuration values.

## 2. Policy requirements

- Secrets must never be committed to source control.
- Credentials must not be printed in terminal logs, CI output, or scan reports.
- Sensitive configuration files must be excluded through `.gitignore`.
- Local secret and state files must have restrictive filesystem permissions.
- Kubernetes credentials must be stored in Kubernetes Secrets or an approved secret-management service.
- Applications must receive only the credentials they require.
- Secrets must be rotated after suspected exposure, unauthorized access, or compromise.
- Production credentials must not be reused in development environments.

## 3. Technical controls

- Use Gitleaks to scan repository history.
- Use restricted file permissions for Terraform variable files and state.
- Use protected secret storage in CI/CD systems.
- Avoid embedding credentials in container images, Dockerfiles, or application source code.
- Restrict Kubernetes Secret access through RBAC.
- Redact secret values in reports and evidence.

## 4. Incident response

Suspected exposure must be reported immediately to the Platform Team Lead and CTO. Affected credentials must be rotated, exposure scope assessed, and remediation documented.

## 5. Accountability

The Platform Team Lead coordinates secure handling and rotation. Engineers implement controls. The Compliance Officer reviews evidence and exceptions. The CTO approves significant exceptions and incident response decisions.
