# Troubleshooting guide

Diagnose one boundary at a time. Keep the error output, identify the stage that failed, and verify the expected behavior again after a corrective action. Do not grant broad access or disable authentication simply to get a successful response.

| Symptom | Diagnostic and response |
|---|---|
| Cloud Build `PERMISSION_DENIED` / `serviceusage.services.use` immediately after bootstrap | Confirm the Cloud Build API, active identity, build-list access and existing IAM assignments. In Week 7, a retry succeeded without IAM changes; a temporary initialization or propagation delay is plausible but unconfirmed. If a retry still fails, stop and seek authorized administrator assistance. |
| Bootstrap reports that resources already exist | Expected on a retry. Check that the registry format, runtime identity and bucket are correct. The bootstrap checks existing resources and reapplies private bucket settings. |
| Load balancer setup fails partway through | Inspect the named forwarding rules, proxies, URL map, backend, NEG, IP and certificate before proceeding. The create-oriented script is not a fully idempotent repair procedure. Resolve partial resources deliberately rather than repeatedly invoking it. |
| Managed certificate remains `PROVISIONING` | Verify the DNS-only A record, public DNS resolution, certificate domain, HTTPS proxy attachment and forwarding rule. Allow provisioning to complete; do not send tokens over HTTP or bypass certificate verification. |
| Anonymous request returns 403 | Expected for the private Cloud Run service. If an intended authenticated request also fails, confirm the active identity, valid token, endpoint and invocation authorization. Do not make the service public. |
| Storage endpoint fails or returns 502 | Check `PATTERNPROOF_BUCKET`, attached service account, bucket existence, bucket-level Object Creator binding and application logs. Verify an authenticated write and the actual stored object. |
| Pattern validation returns HTTP 200 with `needs-review` | The request was processed successfully and the validator identified sample issues. Examine the issue codes; HTTP success does not mean the pattern passed. |
| Locust reports `gaierror(-3)` or very high tail latency | Check DNS before testing and record failures, client percentiles and server metrics. DNS failures recurred at 500 users even after successful preliminary checks. The root cause remains unresolved; isolate the load generator and network before claiming an application optimization. |
| WIF or IAP permission denied | Preserve the permission evidence and retain authenticated Cloud Shell deployment and private Cloud Run invocation. WIF creation was blocked in Week 3; PatternProof IAP configuration was blocked in Week 7. Do not bypass administrator restrictions. |
| Git diff appears to stop at a colon | Press `q` to exit the pager, or use `git --no-pager diff`. |

## Read-only checks

```bash
gcloud config get-value project
gcloud auth list
gcloud services list --enabled --filter='config.name=cloudbuild.googleapis.com'
gcloud builds list --region=us-central1 --limit=5
gcloud run services describe patternproof-cloud --region=us-central1
gcloud run revisions list --service=patternproof-cloud --region=us-central1
```

For DNS and certificate issues, use the checks in the [deployment guide](deployment-guide.md). For storage and IAM evidence, see the [secure infrastructure report](../04-secure-infrastructure/README.md). If an application revision is unhealthy and a known-good revision remains available, use the [rollback guide](rollback-guide.md).
