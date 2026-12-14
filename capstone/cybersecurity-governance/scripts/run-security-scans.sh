#!/bin/bash

set -u
umask 077

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
cd "$ROOT" || exit 1

CAPSTONE="capstone/cybersecurity-governance"
STAMP=$(date +%Y%m%d-%H%M%S)
OUT="$CAPSTONE/evidence/run-$STAMP"

mkdir -p "$OUT"

TRIVY="$HOME/.local/bin/trivy"
GITLEAKS="$HOME/.local/bin/gitleaks"
KUBESCORE="$HOME/.local/bin/kube-score"

echo "======================================"
echo "HARBORLIGHT SECURITY SCAN"
echo "Started: $(date)"
echo "Evidence: $OUT"
echo "======================================"

FAILED=0

run_check() {
    NAME="$1"
    shift

    echo ""
    echo "===== $NAME ====="

    if "$@"; then
        echo "RESULT: PASS"
    else
        RC=$?
        echo "RESULT: REVIEW REQUIRED (exit code $RC)"
        FAILED=$((FAILED + 1))
    fi
}

# Record tool versions
{
    echo "Security Scan Tool Versions"
    echo "Date: $(date)"
    "$TRIVY" --version
    "$GITLEAKS" version
    "$KUBESCORE" version
    kubectl version --client
    tofu version
    docker --version
} > "$OUT/tool-versions.txt" 2>&1

# Export live Kubernetes resources
run_check "Export Kubernetes manifests" sh -c \
    'kubectl get deployments,services,networkpolicies -n default -o yaml > "$1"' \
    _ "$OUT/kubernetes-manifests.yaml"

# Scan the fixed Flask image
run_check "Trivy Flask image scan" \
    "$TRIVY" image --scanners vuln \
    --severity HIGH,CRITICAL \
    --format json \
    --output "$OUT/flask-image.json" \
    week-4-web:capstone-fixed

"$TRIVY" image --scanners vuln \
    --severity HIGH,CRITICAL \
    week-4-web:capstone-fixed \
    > "$OUT/flask-image.txt" 2>&1 || FAILED=$((FAILED + 1))

# Scan Terraform configuration
run_check "Trivy Terraform configuration scan" \
    "$TRIVY" config \
    --severity HIGH,CRITICAL \
    --format json \
    --output "$OUT/terraform.json" \
    week-5

"$TRIVY" config --severity HIGH,CRITICAL \
    week-5 > "$OUT/terraform.txt" 2>&1 || FAILED=$((FAILED + 1))

# Scan live Kubernetes manifests
if [ -f "$OUT/kubernetes-manifests.yaml" ]; then
    run_check "Trivy Kubernetes manifest scan" \
        "$TRIVY" config \
        --severity HIGH,CRITICAL \
        --format json \
        --output "$OUT/kubernetes-trivy.json" \
        "$OUT/kubernetes-manifests.yaml"

    "$TRIVY" config --severity HIGH,CRITICAL \
        "$OUT/kubernetes-manifests.yaml" \
        > "$OUT/kubernetes-trivy.txt" 2>&1 || FAILED=$((FAILED + 1))
fi

# Scan complete Git history
run_check "Gitleaks full Git history scan" \
    "$GITLEAKS" git \
    --redact=100 \
    --report-format json \
    --report-path "$OUT/gitleaks-history.json" \
    .

# Analyze Kubernetes workload recommendations
if [ -f "$OUT/kubernetes-manifests.yaml" ]; then
    run_check "kube-score workload analysis" \
        "$KUBESCORE" score "$OUT/kubernetes-manifests.yaml" \
        --output-format ci > "$OUT/kube-score-report.txt" 2>&1
fi

# Record RBAC checks
{
    echo "Application service account"
    kubectl auth can-i get pods \
        --as=system:serviceaccount:default:default -n default
    kubectl auth can-i get deployments \
        --as=system:serviceaccount:default:default -n default
    kubectl auth can-i get secrets \
        --as=system:serviceaccount:default:default -n default
    kubectl auth can-i list secrets \
        --as=system:serviceaccount:default:default -n default
    kubectl auth can-i create pods \
        --as=system:serviceaccount:default:default -n default

    echo ""
    echo "Prometheus service account"
    kubectl auth can-i get pods \
        --as=system:serviceaccount:monitoring:prometheus-server -n monitoring
    kubectl auth can-i get services \
        --as=system:serviceaccount:monitoring:prometheus-server -n monitoring
    kubectl auth can-i get secrets \
        --as=system:serviceaccount:monitoring:prometheus-server -n monitoring
} > "$OUT/rbac-checks.txt" 2>&1

# Record known NetworkPolicy verification limitation
cat > "$OUT/network-policy-status.txt" <<'POLICY'
NetworkPolicy: db-ingress-from-web
Protected selector: app=db
Allowed sources: app=web, app=postgres-exporter
Allowed port: TCP 5432

Local CNI: kindnet
NetworkPolicy enforcement: UNVERIFIED

Authorized and unauthorized connectivity tests did not
establish successful authorized connectivity and blocked
unauthorized connectivity. Do not report enforcement as passed.
POLICY

chmod 600 "$OUT"/*

echo ""
echo "======================================"
echo "SECURITY SCAN COMPLETE"
echo "Finished: $(date)"
echo "Evidence folder: $OUT"
echo "Checks requiring review: $FAILED"
echo "======================================"

exit 0
