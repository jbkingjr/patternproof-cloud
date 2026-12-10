# Deployment guide

## 1. Prepare the environment

Use an authorized Google Cloud project, authenticated Cloud Shell, and a GitHub checkout. Confirm the active account and project before creating billable resources. The deployer needs the permissions to enable APIs, provision the named resources, submit builds, deploy Cloud Run and invoke the private service. The application uses Node.js 22 and Docker through Cloud Build; no downloaded service-account key is needed for this release path.

```bash
cd ~
git clone https://github.com/jbkingjr/patternproof-cloud.git
cd patternproof-cloud
git log -1 --oneline
gcloud config get-value project
gcloud auth list
```

If a checkout already exists, inspect its working tree and synchronize it with the intended release before running the pipeline. Review the active project and confirm that the resource names are dedicated to PatternProof. Choose a hostname you control; the historical demonstration hostname was `patternproof.emberpeakdev.com`.

## 2. Deploy the application

From the repository root:

```bash
time bash deploy-pipeline.sh
```

Enter the active project ID when prompted. [The pipeline](../../deploy-pipeline.sh) calls [the bootstrap script](../../scripts/bootstrap-gcp.sh), builds and tests the container in Cloud Build, pushes a timestamp-tagged image to Artifact Registry, deploys Cloud Run and performs an authenticated health check. Expect all six tests to pass, Cloud Build success, a ready revision and `PIPELINE COMPLETED SUCCESSFULLY`. If submission fails, follow the [troubleshooting guide](troubleshooting-guide.md) before retrying. Do not assume a successful bootstrap means the application was deployed.

```bash
SERVICE_URL="$(gcloud run services describe patternproof-cloud \
  --region=us-central1 --format='value(status.url)')"
curl -sS -o /dev/null -w 'HTTP %{http_code}\n' "$SERVICE_URL/api/health"
curl -fsS -H "Authorization: Bearer $(gcloud auth print-identity-token)" \
  "$SERVICE_URL/api/health"
```

Expected: anonymous HTTP 403 and authenticated `status: ok`, with `phase: week-7-final` for the final application. Record the ready revision and image tag. Automatic GitHub CI is separate from this manually initiated deployment.

## 3. Provision external routing and monitoring

In a fresh environment with no existing PatternProof load balancer components, run:

```bash
HOST=patternproof.emberpeakdev.com
time bash scripts/setup-load-balancer.sh "$HOST"
```

Confirm the active project. Use the IP returned by the script to create a DNS-only Cloudflare A record for the selected hostname. Do not reuse a historical IP. This DNS step is manual. Verify resolution and the managed certificate:

```bash
dig @8.8.8.8 "$HOST" A +short
dig @1.1.1.1 "$HOST" A +short
gcloud compute ssl-certificates describe patternproof-ssl --global \
  --format='yaml(name,managed.status,managed.domainStatus)'
gcloud monitoring dashboards create \
  --config-from-file=monitoring/week6-dashboard.json
```

Wait for the certificate to report `ACTIVE` and verify HTTPS before transmitting credentials. Create the dashboard only if a suitable one does not already exist. Record its ID for cleanup. Its saved display name contains Week 6; renaming it in the console is optional. The [load balancer script](../../scripts/setup-load-balancer.sh) creates named resources and is not a general idempotent repair script.

## 4. Release acceptance

- Test direct and external HTTPS health requests with and without credentials; expect authenticated success and anonymous denial.
- Submit valid and intentionally inconsistent synthetic patterns to `/api/validate`; verify the application result as well as HTTP status.
- Invoke `/api/storage-smoke-test` using an authenticated HTTPS POST, verify `created`, and independently list the resulting object in the private sample bucket. Confirm anonymous denial and the runtime identity and bucket settings.
- Verify the browser interface with the authenticated Cloud Run proxy if needed; stop the proxy when finished.
- Run only authorized synthetic performance tests, preserve their output, and inspect the dashboard. Follow the [performance reproduction procedure](../05-load-balancing/performance-report.md).

The [security report](../04-secure-infrastructure/README.md) contains exact test commands and evidence. The [CI/CD report](../02-cicd-pipeline/README.md) describes the verified stages and release history. Preserve screenshots, CSV output and source-control identifiers before cleanup.
