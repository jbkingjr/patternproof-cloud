#!/usr/bin/env bash
set -euo pipefail

PROJECT_ID="$(gcloud config get-value project 2>/dev/null)"
REGION="us-central1"
SERVICE="patternproof-cloud"
REPOSITORY="cloud-run-source-deploy"
BUCKET="patternproof-${PROJECT_ID}-samples"
SA_EMAIL="patternproof-runtime@${PROJECT_ID}.iam.gserviceaccount.com"

if [[ -z "$PROJECT_ID" || "$PROJECT_ID" == "(unset)" ]]; then
  echo "ERROR: No active GCP project."
  exit 1
fi

echo "Project: $PROJECT_ID"
echo "WARNING: This script deletes PatternProof cloud resources."
echo "Save all screenshots, logs and test results first."

read -r -p "Type DELETE $PROJECT_ID to confirm: " CONFIRM
[[ "$CONFIRM" == "DELETE $PROJECT_ID" ]] || exit 1

echo "=== Delete forwarding rules ==="

gcloud compute forwarding-rules delete \
  patternproof-http-rule patternproof-https-rule \
  --global --quiet

echo "=== Delete proxies ==="

gcloud compute target-https-proxies delete \
  patternproof-https-proxy --global --quiet

gcloud compute target-http-proxies delete \
  patternproof-http-proxy --global --quiet

echo "=== Delete certificate and URL map ==="

gcloud compute ssl-certificates delete \
  patternproof-ssl --global --quiet

gcloud compute url-maps delete \
  patternproof-map --global --quiet

echo "=== Delete backend and NEG ==="

gcloud compute backend-services delete \
  patternproof-backend --global --quiet

gcloud compute network-endpoint-groups delete \
  patternproof-neg --region="$REGION" --quiet

echo "=== Release external IP ==="

gcloud compute addresses delete \
  patternproof-lb-ip --global --quiet

echo "=== Delete Cloud Run service ==="

gcloud run services delete "$SERVICE" \
  --region="$REGION" --quiet

echo "=== Optional persistent resource cleanup ==="
echo "Bucket: gs://$BUCKET"
echo "Repository: $REPOSITORY"
echo "Service account: $SA_EMAIL"
echo "Only proceed if these resources contain no data or images"
echo "that need to be retained and are not shared with other apps."

read -r -p "Type PURGE to delete these resources: " PURGE

if [[ "$PURGE" == "PURGE" ]]; then
  gcloud storage rm --recursive "gs://$BUCKET"

  gcloud artifacts repositories delete "$REPOSITORY" \
    --location="$REGION" --quiet

  gcloud iam service-accounts delete "$SA_EMAIL" --quiet
else
  echo "Persistent resources retained."
fi

echo "=== Monitoring dashboards ==="
gcloud monitoring dashboards list \
  --format="table(name,displayName)"

echo "Manually delete the PatternProof Week 6 dashboard."
echo "Manually remove the temporary Cloudflare DNS record."

echo "=== Final resource inventory ==="

gcloud run services list
gcloud compute forwarding-rules list
gcloud compute target-http-proxies list
gcloud compute target-https-proxies list
gcloud compute ssl-certificates list
gcloud compute url-maps list
gcloud compute backend-services list
gcloud compute network-endpoint-groups list
gcloud compute addresses list
gcloud artifacts repositories list
gcloud storage buckets list
gcloud iam service-accounts list

echo "=== SCRIPT COMPLETED ==="
echo "Review inventory and complete manual cleanup steps."
