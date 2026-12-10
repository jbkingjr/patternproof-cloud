# Week 3 decision log

- **Primary runtime: Cloud Run**, not GKE. Matches Weeks 1–2 scope; avoids managing a cluster for a single small service.
- **Production CI/CD: GitHub Actions**. Jenkins and Docker Hub are lab-demonstrated alternatives, not evidence PatternProof itself is deployed.
- **Container: Docker**, packaged with a Next.js standalone server listening on 8080.
- **Images: Artifact Registry**, one repository per active GCP lab project; avoid `latest` in deployment workflows.
- **Security:** Preview endpoint is deliberately sample-only. Cloud Run workflow deploys *private* by default; Firebase Authentication and private uploads are future work.
- **GKE/Helm:** Keep as evaluated orchestration option for later expansion, not part of current MVP runtime.
- **Rebuild:** Vocareum project IDs may change; deployment script reads active project; Terraform/IAM setup remains future work.
- **Validation scope:** Detect row gaps, duplicate row numbers, declared counts versus simple stitch token counts; unknown stitch tokens are not guessed.

# Week 6 decision log

- **Primary runtime:** Retain Cloud Run rather than migrate
  the application to Compute Engine or GKE.

- **External load balancing:** Use a global external
  Application Load Balancer with a serverless NEG
  connected to the existing Cloud Run service.

- **DNS:** Use Cloudflare DNS with a dedicated subdomain.
  Keep the record in DNS-only mode for Google-managed
  certificate provisioning.

- **TLS:** Use a Google-managed SSL certificate.
  Authenticated requests must use HTTPS.

- **Scaling:** Configure two minimum instances, six maximum
  instances, concurrency of 10, one vCPU, and 512 MiB
  memory per container during performance testing.

- **Health:** Configure an HTTP startup probe using the
  existing /api/health endpoint.

- **Authentication:** Retain Cloud Run IAM authentication.
  Verify both authorized and unauthorized requests through
  the external load balancer.

- **Storage:** Preserve the dedicated runtime service account,
  private Cloud Storage bucket, and least-privilege IAM
  configuration established in Week 5.

- **Traffic simulation:** Use Locust with synthetic pattern
  validation and health requests. Authentication tokens
  are supplied through environment variables and are never
  committed to source control.

- **Monitoring:** Track CPU utilization, instance count,
  request rate, and request latency. Preserve dashboard
  configuration as reusable JSON.

- **Performance:** Testing demonstrated scale-out from two
  to five instances and subsequent scale-in. Transient DNS
  and connection failures require further investigation.

- **CDN:** Defer caching for authenticated application
  responses and private data. Evaluate CDN delivery for
  public static assets in a future implementation.

- **Reproducibility:** Preserve load balancer setup and
  resource cleanup as separate scripts. Do not create
  billable infrastructure automatically during CI checks.

- **Remaining security work:** Customer sign-in, per-seller
  authorization, data ownership checks, and ingress
  restrictions remain future implementation tasks.

- **Verification boundary:** The load balancer was created
  manually and tested in Week 6. The consolidated setup
  script requires end-to-end verification in a fresh
  environment during Week 7.

# Week 7 decision log — final implementation

The preceding entries preserve the decisions and verification boundaries at the time they were written. The following records the final state; it supersedes earlier planned or pending verification statements where noted.

- **Cloud delivery:** Retain GitHub Actions for push/PR CI and the authenticated Cloud Shell pipeline for cloud release. WIF pool creation was denied in Week 3; do not introduce downloaded service-account keys to bypass that restriction. Cloud Build performs build/test/publish, followed by Cloud Run deployment and authenticated health verification. The legacy workflows are retained for history, not as the final release path.
- **Reproducibility:** The Week 7 fresh-project bootstrap created required resources. Initial Cloud Build submission failed on `serviceusage.services.use`; diagnostics confirmed the enabled API and build-list access. Retry succeeded without permission or code changes. Initialization or permission propagation is plausible, not proven. Retain the tested scripts and document the retry procedure rather than add untested automatic retries.
- **Routing:** The consolidated load-balancer setup script succeeded on its first execution in Week 7 (3m 35.309s). Use it for fresh deployments; partial-failure recovery requires inspection rather than a blind rerun. Cloudflare DNS-only configuration and certificate activation remain separate steps. HTTPS and authenticated application requests were verified. Do not claim HTTP redirection or restricted direct ingress.
- **Monitoring:** Recreate the four-chart dashboard using the Week 6 JSON (1.764s in Week 7). Retain the 60% CPU reference line as a visual guide only. Request logging was enabled at the load balancer; comprehensive security audit alerts remain future work.
- **Identity and storage:** Reverified direct and external authentication, the dedicated runtime identity and bucket-scoped Object Creator grant. Private bucket settings were verified and two synthetic objects independently listed by the end of testing. Runtime read/delete denials were not independently exercised; broader project administrative access remains distinct from workload access.
- **IAP and governance:** Enabled the IAP API, but Cloud Run IAM policy modification was denied by the temporary account's permissions. Preserve authenticated invocation rather than make the service public. IAP was demonstrated separately in the Week 4 Timesheet lab. Production administrative protection, seller identity, ownership checks, retention and isolation remain requirements before handling real customer files. See the [final governance policy](../portfolio/03-governance-compliance/Governance_and_Compliance_Policy.pdf).
- **Scaling and performance:** Retain the tested revision configuration: two minimum, six maximum, concurrency ten, one vCPU, 512 MiB. Week 7 repeated the 500-user workload and observed 2 → 4 → 3 → 2 instances. Ten DNS failures recurred, with 50 ms median and 1,900 ms p99 latency. Do not attribute scaling to a demonstrated CPU threshold crossing or claim the network issue was resolved. Preserve raw CSV data and compare typical and tail latency; dedicate future load-generator capacity and investigate DNS/connection behavior.
- **Release and recovery:** Use the final prototype branding and health marker `week-7-final` without altering validation logic. Deploy a second revision, roll traffic back to the original revision, verify its health marker, then restore the latest revision. The observed command durations were 18.898s and 17.802s respectively; zero downtime was not measured.
- **Source and build integrity:** Commit `35fe845` preserves the final branding, Python ignore rules and Week 7 CSV evidence; CI run #9 passed. Keep the application and tested infrastructure scripts unchanged during portfolio assembly. Dependency locks and stronger image/version provenance remain future improvements.
- **Resource lifecycle:** Automated cleanup completed in 2m 11.300s. The monitoring dashboard, remaining Cloud Build buckets and DNS record were manually removed. Final inventory showed zero active resources in the listed categories; the default compute identity was retained. Preserve historical evidence, not an unnecessarily running lab environment.
- **Portfolio:** Organize the five required components, operational runbooks and selected redacted evidence under `portfolio/`. The root README is the assessment entry point. Individual confirmation and Scrum submissions remain separate. No new technical deployment is claimed for the documentation phase.

Evidence: [CI/CD](../portfolio/02-cicd-pipeline/README.md), [security](../portfolio/04-secure-infrastructure/README.md), [performance](../portfolio/05-load-balancing/performance-report.md), [operational guides](../portfolio/06-operational-documentation/README.md), [evidence index](../portfolio/evidence/README.md).
