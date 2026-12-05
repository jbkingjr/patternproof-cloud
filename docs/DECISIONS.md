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
