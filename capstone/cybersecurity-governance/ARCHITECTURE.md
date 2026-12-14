# Application and Security Architecture

## Environment

The capstone application runs locally on macOS using Docker Desktop
Kubernetes. The application namespace is default; monitoring resources
run in the monitoring namespace.

## Components

```mermaid
flowchart TD
    User[Application User]
    Web[Flask Web Deployment]
    DB[(PostgreSQL Database)]
    Exporter[PostgreSQL Exporter]
    Prom[Prometheus Monitoring]
    Policy[Database NetworkPolicy]
    CNI[kindnet CNI]
    Scan[Security Scan Script]
    Evidence[Timestamped Evidence]

    User --> Web
    Web -->|TCP 5432| DB
    Exporter -->|Database metrics| DB
    Prom -->|Scrape metrics| Exporter
    Policy -.->|Selects app=db; allows web and exporter| DB
    CNI -.->|Enforcement unverified| Policy
    Scan --> Evidence
Security controls

Flask web workload runs as a non-root user.

Web container prevents privilege escalation and drops capabilities.

Web container uses a read-only root filesystem.

PostgreSQL ingress policy is configured for TCP 5432 from web and exporter pod selectors.

Application service-account authorization checks deny the tested permissions.

Prometheus service account can read pods and services but cannot read Kubernetes secrets.

Terraform variable and state files are protected with owner-only permissions and excluded from Git tracking.

Gitleaks scans the full Git history.

Trivy scans the Flask image and selected configuration manifests.

Architecture limitations

The local CNI is kindnet, and NetworkPolicy enforcement is unverified. The policy object exists, but successful enforcement has not been demonstrated.

The Kubernetes manifest scan covers selected resources in the default namespace, not every resource in every namespace.

The Docker Desktop environment differs from the Ubuntu/k3s environment described in the original rebuild instructions.
