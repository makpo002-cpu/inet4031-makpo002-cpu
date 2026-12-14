# INET4031 Repository and Cybersecurity Governance Capstone

This repository contains the INET4031 lab work and the Cybersecurity Governance Capstone.

The capstone is located in `capstone/cybersecurity-governance/`.

## Cybersecurity Governance Capstone

The capstone includes:

- Security controls inventory (`controls.csv`)
- Risk register (`risk-register.md`)
- Access control policy
- Vulnerability management policy
- Secrets handling policy
- Security scanning automation
- Timestamped scan evidence
- Architecture documentation
- Technical runbook
- Tool versions and Python requirements
- Rebuild gaps and limitations

## 1. Prerequisites

The local implementation was tested on an Intel Mac using Docker Desktop Kubernetes.

Required tools:

- Docker Desktop with Kubernetes enabled
- Docker
- kubectl
- OpenTofu
- Helm
- Trivy
- Gitleaks
- kube-score
- Git
- Python 3

The tested tool versions are documented in `capstone/cybersecurity-governance/TOOL-VERSIONS.txt`.

The local Trivy, Gitleaks, and kube-score executables were installed under `$HOME/.local/bin`.

## 2. Start and verify Kubernetes

Start Docker Desktop and enable its Kubernetes cluster.

From the repository root, run:

```bash
kubectl config current-context
kubectl get nodes
kubectl get pods --all-namespaces
```

The local context used during the assessment was `docker-desktop`.

## 3. Build the Flask application image

The Kubernetes web deployment references the image `week-4-web:latest`.

Build it from the application directory:

```bash
docker build -t week-4-web:latest ./week-4/app
```

Verify the image exists:

```bash
docker image inspect week-4-web:latest
```

Docker Desktop Kubernetes can use locally built images when configured to use the Docker Desktop image store.

## 4. Configure Terraform variables

Move into the Week 5 infrastructure directory:

```bash
cd week-5
```

Create a local variable file from the example:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit the file:

```bash
nano terraform.tfvars
```

Replace the example values with strong, unique values for:

- `postgres_user`
- `postgres_password`
- `postgres_db`
- `flask_secret_key`

Save the file and return to the repository root:

```bash
cd ..
```

**Security warning:** Never commit `terraform.tfvars`, Terraform state files, or real credentials. Terraform state can contain sensitive values in plaintext. The `.gitignore` excludes the local variable and state files, but these files must still be protected on the computer.

## 5. Initialize and deploy with OpenTofu

From the repository root:

```bash
cd week-5
tofu init
tofu validate
tofu plan
```

Review the plan before applying it. Stop if it proposes unexpected resource deletions or replacements.

If the plan is appropriate, deploy:

```bash
tofu apply
```

Review the proposed changes and approve the deployment when ready.

Return to the repository root:

```bash
cd ..
```

## 6. Verify the deployment

Check the Kubernetes deployments, pods, services, and persistent volume claims:

```bash
kubectl get deployments
kubectl get pods
kubectl get services
kubectl get pvc
```

The expected application resources include:

- `web`
- `db`
- `postgres-exporter`

Confirm the web and database deployments become ready before testing the application.

## 7. Access the Flask application

Start port forwarding:

```bash
kubectl port-forward service/web 5000:5000
```

Keep this terminal window open.

Open the application in a browser:

[http://localhost:5000](http://localhost:5000)

Stop port forwarding with `Control + C` when finished.

## 8. Run cybersecurity evidence collection

From the repository root, run:

```bash
bash capstone/cybersecurity-governance/scripts/run-security-scans.sh
```

The script creates a timestamped evidence directory under:

`capstone/cybersecurity-governance/evidence/`

Review the generated reports, including:

- Flask image scan
- Terraform scan
- Kubernetes manifest scan
- Gitleaks history report
- kube-score report
- RBAC checks
- NetworkPolicy status
- Tool versions

A successful script execution does not mean every security control passed. Review the findings and compare them with `controls.csv` and `risk-register.md`.

## 9. Review security documentation

The main capstone documentation is located in:

`capstone/cybersecurity-governance/`

Important files:

- `ARCHITECTURE.md`
- `RUNBOOK.md`
- `REBUILD-GAPS.md`
- `controls.csv`
- `risk-register.md`
- `policies/`
- `evidence/`
- `scans/`

Before presenting results, review the before-and-after scan reports and identify any findings that remain unresolved.

## 10. Cleanup and data protection

Stop any active port-forwarding session with `Control + C`.

Do not run `tofu destroy` unless you intentionally want to remove the infrastructure. Destroying the deployment can remove the database persistent volume claim and its data.

Do not delete Terraform state or database storage as part of routine cleanup.

## 11. Known limitations

The implementation was tested using Docker Desktop Kubernetes on macOS. It was not rebuilt in the Ubuntu/k3s environment specified in the original lab instructions.

Additional limitations:

- NetworkPolicy enforcement was not verified with the local kindnet networking plugin.
- The Flask image scan still reported 50 HIGH findings and zero CRITICAL findings in the documented assessment.
- The identified fixable zlib finding was removed, but the remaining findings require review.
- The fixed Flask image was not deployed to the running Kubernetes web workload during the documented assessment.
- The database and PostgreSQL exporter have outstanding kube-score recommendations.
- Terraform scanning did not evaluate local variable values.

These limitations are documented in `REBUILD-GAPS.md` and `risk-register.md`. They should be presented as outstanding risks, not completed security controls.

## 12. Rebuild validation

For a complete rebuild in the required lab environment:

1. Clone the repository in the Ubuntu/k3s environment or the instructor-approved environment.
2. Install the required tools.
3. Configure the Kubernetes cluster.
4. Build and deploy the Flask application.
5. Verify the database, web application, and services.
6. Run the security evidence collection script.
7. Verify NetworkPolicy enforcement using a supported CNI.
8. Review and document remaining security findings.

The Docker Desktop implementation is a documented local adaptation and does not establish that the Ubuntu/k3s rebuild has been completed.
