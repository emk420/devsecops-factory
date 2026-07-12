#!/bin/bash
# Security scanning script

set -e

echo " Running security scans..."

# Check if Trivy is installed
if ! command -v trivy &> /dev/null; then
    echo " Installing Trivy..."
    curl -sfL https://raw.githubusercontent.com/aquasecurity/trivy/main/contrib/install.sh | sh -s -- -b /usr/local/bin v0.45.0
fi

# Scan filesystem
echo " Scanning filesystem for vulnerabilities..."
trivy fs --security-checks vuln,secret,config --severity HIGH,CRITICAL ~/devsecops-factory/app/wordpress-app

# Scan Docker image
echo " Scanning Docker image..."
docker build -t wordpress-scan ~/devsecops-factory/app/wordpress-app
trivy image --severity HIGH,CRITICAL wordpress-scan

# Scan for secrets
echo " Scanning for secrets in codebase..."
grep -r -E "password|secret|key|token" ~/devsecops-factory/app/wordpress-app --exclude-dir=.git || true

echo " Security scan complete!"
