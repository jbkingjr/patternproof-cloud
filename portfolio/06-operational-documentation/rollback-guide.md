# Revision rollback and restoration

Cloud Run revisions allow a traffic change without rebuilding a container. Use a known-good revision and verify it before restoring a later release. This procedure assumes the authorized service and its HTTPS routing still exist.

## 1. Identify the revisions

```bash
gcloud run revisions list --service=patternproof-cloud --region=us-central1
gcloud run services describe patternproof-cloud --region=us-central1 \
  --format='yaml(status.latestReadyRevisionName,status.traffic)'
```

Record the current revision and select a previously verified revision from the actual output. Set `OLD_REVISION` to that revision name before running the following command; do not use historical IDs in a new project. Confirm the selected revision's configuration and data compatibility before redirecting traffic. Set `DOMAIN` to the active trusted HTTPS endpoint.

## 2. Roll back and verify

```bash
time gcloud run services update-traffic patternproof-cloud \
  --region=us-central1 --to-revisions="${OLD_REVISION:?Set known-good revision}=100"
gcloud run services describe patternproof-cloud --region=us-central1 \
  --format='yaml(status.traffic)'
curl -fsS --max-time 30 \
  -H "Authorization: Bearer $(gcloud auth print-identity-token)" \
  "${DOMAIN:?Set active HTTPS endpoint}/api/health"
```

Verify 100% traffic to the intended revision, successful health response, and the expected version marker. If routing has not converged, recheck before taking further action. For a real incident, also verify application behavior and storage compatibility; do not restore an unhealthy revision.

## 3. Restore the latest verified release

Once the latest ready revision is confirmed suitable for release:

```bash
time gcloud run services update-traffic patternproof-cloud \
  --region=us-central1 --to-latest
gcloud run services describe patternproof-cloud --region=us-central1 \
  --format='yaml(status.traffic)'
curl -fsS --max-time 30 \
  -H "Authorization: Bearer $(gcloud auth print-identity-token)" \
  "${DOMAIN:?Set active HTTPS endpoint}/api/health"
```

`--to-latest` also restores normal traffic assignment to the latest ready revision for subsequent deployments. Recheck health, access controls and business functionality.

## Verified Week 7 demonstration

| Operation | Observed outcome |
|---|---|
| Rollback to `patternproof-cloud-00001-h8t` | 100% traffic; HTTP 200; `week-3-prototype`; 18.898 seconds |
| Restore `patternproof-cloud-00002-g88` | 100% traffic; HTTP 200; `week-7-final`; 17.802 seconds |

Both durations measure the traffic-update command, not application downtime. Continuous availability was not tested. The demonstration used a branding/health-marker change, not a simulated data-loss incident. See the [CI/CD report](../02-cicd-pipeline/README.md#revision-rollback-and-recovery) for the actual command evidence.
