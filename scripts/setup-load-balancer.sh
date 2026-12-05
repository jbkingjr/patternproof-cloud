#!/usr/bin/env bash
set -euo pipefail

PROJECT_ID="$(gcloud config get-value project 2>/dev/null)"
REGION="us-central1"
SERVICE="patternproof-cloud"
DOMAIN="${1:-patternproof.emberpeakdev.com}"

if [[ -z "$PROJECT_ID" || "$PROJECT_ID" == "(unset)" ]]; then
  echo "ERROR: No active GCP project."
  exit 1
fi

echo "Project: $PROJECT_ID"
echo "Region: $REGION"
echo "Service: $SERVICE"
echo "Domain: $DOMAIN"
echo "This script creates billable load balancer resources."

read -r -p "Type $PROJECT_ID to confirm: " CONFIRM
[[ "$CONFIRM" == "$PROJECT_ID" ]] || exit 1

echo "=== Verify Cloud Run service ==="

gcloud run services describe "$SERVICE" \
  --region="$REGION" \
  --project="$PROJECT_ID" >/dev/null

echo "=== Create serverless NEG ==="

gcloud compute network-endpoint-groups create patternproof-neg \
  --region="$REGION" \
  --network-endpoint-type=serverless \
  --cloud-run-service="$SERVICE"

echo "=== Create backend service ==="

gcloud compute backend-services create patternproof-backend \
  --global \
  --load-balancing-scheme=EXTERNAL_MANAGED \
  --protocol=HTTP

gcloud compute backend-services add-backend patternproof-backend \
  --global \
  --network-endpoint-group=patternproof-neg \
  --network-endpoint-group-region="$REGION"

gcloud compute backend-services update patternproof-backend \
  --global \
  --enable-logging \
  --logging-sample-rate=1.0

echo "=== Create URL map and HTTP proxy ==="

gcloud compute url-maps create patternproof-map \
  --default-service=patternproof-backend

gcloud compute target-http-proxies create patternproof-http-proxy \
  --url-map=patternproof-map \
  --global

echo "=== Reserve global IP ==="

gcloud compute addresses create patternproof-lb-ip \
  --global \
  --ip-version=IPV4 \
  --network-tier=PREMIUM

gcloud compute forwarding-rules create patternproof-http-rule \
  --global \
  --load-balancing-scheme=EXTERNAL_MANAGED \
  --network-tier=PREMIUM \
  --address=patternproof-lb-ip \
  --target-http-proxy=patternproof-http-proxy \
  --ports=80

echo "=== Configure HTTPS ==="

gcloud compute ssl-certificates create patternproof-ssl \
  --domains="$DOMAIN" \
  --global

gcloud compute target-https-proxies create patternproof-https-proxy \
  --url-map=patternproof-map \
  --ssl-certificates=patternproof-ssl \
  --global

gcloud compute forwarding-rules create patternproof-https-rule \
  --global \
  --load-balancing-scheme=EXTERNAL_MANAGED \
  --network-tier=PREMIUM \
  --address=patternproof-lb-ip \
  --target-https-proxy=patternproof-https-proxy \
  --ports=443

LB_IP="$(gcloud compute addresses describe patternproof-lb-ip \
  --global --format='value(address)')"

echo "=== LOAD BALANCER SETUP COMPLETE ==="
echo "Domain: $DOMAIN"
echo "IP address: $LB_IP"
echo
echo "Manual Cloudflare DNS configuration required:"
echo "Type: A"
echo "Name: $DOMAIN"
echo "Address: $LB_IP"
echo "Proxy status: DNS only"
echo
echo "Verify DNS resolution and wait for the SSL certificate"
echo "to become ACTIVE before sending authenticated requests."
echo "Do not transmit authentication tokens over HTTP."
