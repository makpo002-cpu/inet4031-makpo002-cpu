# Cybersecurity Governance Capstone Runbook

## 1. Purpose

This runbook explains how to execute and review the cybersecurity
checks for the INET4031 application running locally on macOS with
Docker Desktop Kubernetes.

## 2. Prerequisites

- macOS Terminal
- Docker Desktop with Kubernetes enabled
- kubectl
- OpenTofu
- Trivy
- Gitleaks
- kube-score
- Git

Security tools are expected under $HOME/.local/bin.

## 3. Verify the environment

From the repository root:

    kubectl config current-context
    kubectl get nodes
    kubectl get deployments -n default
    kubectl get deployments -n monitoring

The local Kubernetes context used during this assessment was
docker-desktop.

## 4. Run automated security checks

From the repository root:

    bash capstone/cybersecurity-governance/scripts/run-security-scans.sh

The script creates a timestamped evidence directory under:

    capstone/cybersecurity-governance/evidence/

## 5. Review results

Review these files in the generated evidence directory:

- flask-image.txt
- terraform.txt
- kubernetes-trivy.txt
- gitleaks-history.json
- kube-score-report.txt
- rbac-checks.txt
- network-policy-status.txt
- tool-versions.txt

A successful command execution does not mean every security control
passed. Review all findings and compare them with controls.csv and
risk-register.md.

## 6. Known limitations

The local Kubernetes cluster uses kindnet. NetworkPolicy enforcement
was not verified. Connectivity tests did not establish both successful
authorized traffic and blocked unauthorized traffic.

The local Docker Desktop environment is not the Ubuntu/k3s rebuild
environment specified by the original lab instructions.

The Flask image scan still reports 50 HIGH findings and zero CRITICAL
findings. The fixable zlib finding was removed, but remaining findings
require review.

The database and PostgreSQL exporter have outstanding kube-score
recommendations. Do not change database security settings without
testing application connectivity and persistent data behavior.

## 7. Evidence handling

Evidence files are created with restrictive permissions. Do not
publish Terraform state, variable files, credentials, or unredacted
secret material.

Before submission, verify that no secret values appear in screenshots,
reports, or Git-tracked files.

## 8. Recovery and escalation

If a scan fails:

1. Preserve the generated evidence directory.
2. Read the failing command and its exit status.
3. Confirm Docker Desktop and Kubernetes are available.
4. Verify the relevant tool is installed.
5. Record unresolved findings in the risk register.
6. Escalate accepted risks to the designated owner.

Do not claim a control passed when its evidence is inconclusive.
