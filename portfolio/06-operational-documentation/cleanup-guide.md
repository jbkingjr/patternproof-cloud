# Cleanup guide

**Destructive operations:** run only in an authorized project with dedicated temporary PatternProof resources. Preserve any required logs, screenshots, configuration and test results outside the ephemeral environment before deletion. Do not delete shared repositories, buckets, service accounts or DNS records.

## 1. Preserve evidence and verify scope

Stop the Cloud Run proxy and Locust, clear the temporary token, and verify the active project and committed source/evidence:

```bash
unset PATTERNPROOF_TOKEN
gcloud config get-value project
git status --short
git rev-parse HEAD
git rev-parse origin/main
git ls-files portfolio/evidence/performance/week7/
```

Save untracked evidence separately if needed. Review the cleanup script and its named resources before execution. In Week 7 the four raw CSVs were committed; the optional HTML report was not committed.

## 2. Run the verified cleanup script

```bash
time bash scripts/cleanup-gcp.sh
```

Confirm `DELETE` followed by the exact active project ID, as requested by the script. It deletes forwarding rules, proxies, certificate, URL map, backend service, NEG, reserved address and Cloud Run service. At the separate `PURGE` prompt, confirm only if the sample bucket, Artifact Registry repository and runtime service account are dedicated to this project and no longer needed. Otherwise retain them. The script stops on command errors; inspect remaining resources if cleanup is interrupted.

## 3. Remove remaining temporary resources manually

- List Monitoring dashboards and delete only the dedicated PatternProof dashboard, using its current ID.
- List storage buckets and identify any temporary Cloud Build source/log buckets created solely for this project. After saving required logs, delete only confirmed disposable buckets and their contents. Do not assume all buckets in a project are disposable.
- In Cloudflare, remove only the temporary PatternProof A record that points to the released load balancer address. Verify by searching for the hostname in the DNS records.

```bash
gcloud monitoring dashboards list --format='table(name,displayName)'
gcloud storage buckets list --format='table(name,location)'
# After verifying ownership, scope and names:
# gcloud monitoring dashboards delete DASHBOARD_ID --quiet
# gcloud storage rm --recursive gs://CONFIRMED_DISPOSABLE_BUCKET
```

## 4. Verify final inventory

```bash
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
gcloud monitoring dashboards list
gcloud iam service-accounts list
```

Retain default Google service identities and enabled APIs. Verify that the named temporary resources are gone; a shared project need not have an empty inventory. Capture the final results and the DNS search. Normal bucket listing does not establish permanent erasure of soft-deleted data; configured retention can still apply.

## Verified Week 7 outcome

The [cleanup script](../../scripts/cleanup-gcp.sh) completed in **2m 11.300s**. The dedicated sample bucket and its two synthetic objects, container repository and runtime account were removed. The dashboard and two Cloud Build buckets were subsequently removed manually. The final inventory reported zero active resources in the listed resource classes, with the default Compute Engine service account retained. Cloudflare search returned no matching PatternProof record.

![Final GCP inventory](../evidence/cleanup/week7-12-final-inventory.png)

*Figure O1. Final resource verification (7.1 #12.3); default service account email redacted.*

![Cloudflare DNS search after cleanup](../evidence/cleanup/week7-12-dns-removal-verification.png)

*Figure O2. DNS record removal verification (7.1 #12.5).* 

The historical demonstration endpoints are no longer live. Source code, configuration, screenshots and committed performance results remain the reconstruction and assessment record.
