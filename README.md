# PatternProof Cloud

**IT 360 · Final Team Project Portfolio (7.1) · James King · Week 7**

PatternProof Cloud is a browser-based prototype for a fictional digital-pattern marketplace. It helps independent crochet-pattern sellers identify missing or duplicate rows, unsupported stitch tokens, and declared stitch-count mismatches before publication. It uses deterministic validation rules on structured JSON; it does not certify that a finished crochet pattern will work.

**Demonstration status:** the final application and supporting infrastructure were deployed and tested in a fresh Vocareum Google Cloud project, then removed after evidence collection. The custom domain is no longer an active demonstration endpoint. Use synthetic samples only. The source, configuration, reports and evidence remain available here for review and authorized reconstruction.

## Final project deliverables

Start here. The five numbered components correspond directly to the assignment requirements; the sixth provides supporting operational procedures.

| Component | Deliverable | Implementation and evidence |
|---|---|---|
| 01 · Business Project | [One-page business summary (PDF)](portfolio/01-business-project/Business_Project_Summary.pdf) | Business problem, prototype scope and cloud strategy |
| 02 · CI/CD Pipeline & Automated Deployment | [Pipeline report](portfolio/02-cicd-pipeline/README.md) | [Workflow diagram](portfolio/02-cicd-pipeline/pipeline-architecture.png), [CI YAML](.github/workflows/ci.yml), [Dockerfile](Dockerfile), [deployment script](deploy-pipeline.sh), build and rollback evidence |
| 03 · Governance & Compliance Policy | [Two-page policy (PDF)](portfolio/03-governance-compliance/Governance_and_Compliance_Policy.pdf) | ISO/IEC 27001, COBIT, privacy, access controls and [IAP restriction evidence](portfolio/evidence/security/week7-09-iap-permission-restriction.png) |
| 04 · Secure Infrastructure Setup | [Security report](portfolio/04-secure-infrastructure/README.md) | [Authentication flow](portfolio/04-secure-infrastructure/authentication-flow.png), [security checklist](portfolio/04-secure-infrastructure/security-checklist.md), [working storage API evidence](portfolio/evidence/security/week7-05-storage-write-and-denial.png) |
| 05 · Load Balancing & Traffic Simulation | [Infrastructure report](portfolio/05-load-balancing/README.md) | [Network architecture](portfolio/05-load-balancing/network-architecture.png), [performance report](portfolio/05-load-balancing/performance-report.md), [raw Week 7 statistics](portfolio/evidence/performance/week7/week7_stats.csv) |
| 06 · Operational Documentation (supplemental) | [Runbook index](portfolio/06-operational-documentation/README.md) | Deployment, troubleshooting, rollback and cleanup instructions |

[Supporting evidence index](portfolio/evidence/README.md) · [Architecture decision history](docs/DECISIONS.md) · [GitHub Actions history](https://github.com/jbkingjr/patternproof-cloud/actions)

The individual confirmation/semester reflection and weekly Scrum report are separate Canvas submissions, not part of this public technical portfolio.

## Final implementation at a glance

| Layer | Verified implementation |
|---|---|
| Application | Next.js / TypeScript / React, six validator unit tests, sample-only JSON interface and API |
| Container | Multi-stage Docker build; Node.js 22 runtime, non-root user, port 8080 |
| Continuous integration | GitHub Actions on pull requests and pushes to main; tests, application build and Docker build |
| Cloud deployment | Authenticated Cloud Shell script invokes Cloud Build, publishes a versioned Artifact Registry image, deploys Cloud Run and checks health |
| Traffic | Global external Application Load Balancer, serverless NEG, Cloudflare DNS-only A record and Google-managed HTTPS certificate |
| Runtime | Cloud Run in us-central1; revision minimum 2, maximum 6, concurrency 10, 1 vCPU, 512 MiB, startup probe `/api/health` |
| Security | Cloud Run IAM invocation, dedicated runtime service account, ADC, bucket-scoped Storage Object Creator grant, uniform bucket access and public access prevention |
| Observability | Cloud Monitoring CPU, instance count, request rate and latency; load balancer request logging; authenticated Locust 2.48.0 tests |

![Final project network architecture](portfolio/05-load-balancing/network-architecture.png)

Cloudflare provides DNS resolution; application requests travel to Google's external load balancer. The service scales multiple instances of one Cloud Run application, not multiple independently configured backend services.

## Demonstration and verification results

![Final browser interface and valid sample result](portfolio/evidence/application/week7-final-browser-pass.png)

The [valid](portfolio/evidence/application/week7-valid-api-result.png) and [invalid](portfolio/evidence/application/week7-invalid-api-result.png) API samples both returned HTTP 200 because the server processed them successfully; the validation result distinguishes `pass` from `needs-review`. [The final browser error example](portfolio/evidence/application/week7-final-browser-needs-review.png) shows a missing row and count mismatch.

| Verification | Observed result |
|---|---|
| Fresh deployment | Bootstrap completed; initial Cloud Build permission error resolved on retry without an IAM or code change; six unit tests passed |
| Automated load balancer setup | 3m 35.309s; DNS and managed TLS verified separately |
| Dashboard recreation | 1.764s from saved JSON |
| Invocation checks | HTTP 403 without credentials; HTTP 200 with authorized identity token, direct and through external HTTPS |
| Secure storage | Authorized synthetic object writes succeeded; unauthenticated POST denied; two objects independently listed after final smoke test |
| Final application revision | `week-7-final` health marker; deployment completed in 2m 12.413s |
| Revision recovery | Rollback to original revision in 18.898s; restoration in 17.802s; HTTP 200 after each switch |
| Source control | [Commit 35fe845](https://github.com/jbkingjr/patternproof-cloud/commit/35fe8450da85e2f61e4ffe0c5eb88ddf62d29123), CI run #9 passed in 56s |
| Cleanup | Script completed in 2m 11.300s; manual dashboard and build-bucket cleanup followed; [final inventory](portfolio/evidence/cleanup/week7-12-final-inventory.png) and [DNS removal](portfolio/evidence/cleanup/week7-12-dns-removal-verification.png) verified |

The elapsed times above are command execution times, not measured service downtime. The exact cause of the initial Cloud Build permission error was not established.

## Traffic simulation results

| Metric | Week 6 baseline | Week 6 high demand | Week 7 repeat |
|---|---:|---:|---:|
| Configured users | 100 | 500 | 500 |
| Requests | 14,341 | 59,522 | 56,389 |
| Failures | 0 | 16 | 10 |
| Median latency (ms) | 58 | 59 | 50 |
| Mean latency (ms) | 62.08 | 460.04 | 594.06 |
| 95th percentile (ms) | 75 | 98 | 85 |
| 99th percentile (ms) | 170 | 350 | 1,900 |
| Peak instances | 2 | 5 | 4 |

Both 500-user runs used a 50-user/s spawn rate and five-minute configured duration. All three runs produced 130,252 requests and 26 failures. Week 7 reduced the failure count and typical response times but had worse tail latency. DNS-resolution errors recurred under load; the cause was not isolated. The observed Week 7 scaling sequence was 2 → 4 → 3 → 2 instances. The 60% dashboard line was a visual reference, not a manually configured Cloud Run CPU threshold. These are synthetic test results, not a production SLA or multi-tenant authorization test.

See the [complete performance analysis](portfolio/05-load-balancing/performance-report.md), [Week 6 history](docs/WEEK6-PERFORMANCE.md) and [raw Week 7 CSV evidence](portfolio/evidence/performance/week7/week7_stats.csv).

## Repository guide

| Source or configuration | Purpose |
|---|---|
| [app/page.tsx](app/page.tsx) | Browser-based validator interface |
| [Health endpoint](app/api/health/route.ts), [validation endpoint](app/api/validate/route.ts), [storage smoke test](app/api/storage-smoke-test/route.ts) | Application API |
| [package.json](package.json) | Dependencies and test/build commands |
| [Dockerfile](Dockerfile) | Container build and runtime |
| [CI workflow](.github/workflows/ci.yml) | Automated source-control checks |
| [deploy-pipeline.sh](deploy-pipeline.sh) | Verified cloud release path |
| [scripts/bootstrap-gcp.sh](scripts/bootstrap-gcp.sh) | Project-aware infrastructure and IAM setup |
| [scripts/setup-load-balancer.sh](scripts/setup-load-balancer.sh) | Fresh-environment routing and HTTPS provisioning |
| [scripts/cleanup-gcp.sh](scripts/cleanup-gcp.sh) | Confirmed teardown of named project resources |
| [monitoring/week6-dashboard.json](monitoring/week6-dashboard.json) | Dashboard configuration reused in Week 7 |
| [Locust workload](tests/load/locustfile.py), [requirements](tests/load/requirements.txt) | Repeatable synthetic load test |
| [docs/DECISIONS.md](docs/DECISIONS.md) | Historical and final architectural decisions |

The [manual GitHub deployment workflow](.github/workflows/deploy-cloud-run.yml) and [earlier Cloud Shell script](scripts/deploy-cloud-shell.sh) remain historical alternatives. They are not the verified final release path and do not include all current security/runtime settings. Do not use them as substitutes for the primary pipeline.

## Run or reconstruct

For local development with Node.js 22:

```bash
npm install
npm run test
npm run dev
```

For a future authorized GCP demonstration, follow the [deployment guide](portfolio/06-operational-documentation/deployment-guide.md). The primary entry point is `bash deploy-pipeline.sh` from an authenticated Cloud Shell in the intended project. External load balancing is a separate script; DNS, certificate readiness and dashboard creation require additional steps. These resources can incur costs. Preserve evidence and use the [cleanup guide](portfolio/06-operational-documentation/cleanup-guide.md) after testing.

## Known limitations and next steps

- GitHub Actions performs verified CI; direct GitHub-to-GCP deployment with Workload Identity Federation was blocked by lab permissions. Cloud deployment is scripted but manually initiated.
- The IAP API was enabled, but the temporary account could not modify Cloud Run IAM policies to enable IAP. The separate Week 4 Timesheet lab demonstrated IAP; PatternProof retained IAM-based invocation protection.
- Seller sign-in, ownership checks, tenant isolation, retention enforcement, complete audit/alert controls and production data handling are not implemented. Use synthetic data only.
- Runtime read/delete denial tests, direct-ingress restrictions, and HTTP-to-HTTPS redirection were not verified or implemented as applicable. Do not send identity tokens over HTTP.
- Repeated DNS failures and long-tail latency need controlled load-generator/network diagnostics; evaluate connection reuse and concurrency settings before production. Consider caching only public static assets.
- Cloud Run was chosen for the single-service prototype; GKE, Helm, Jenkins, Terraform and Ansible remain lab-demonstrated or evaluated/planned alternatives rather than deployed PatternProof components. Dependency locking and stronger release provenance remain improvements.

The verified application source and four Week 7 performance CSV files are preserved at [the final implementation snapshot](https://github.com/jbkingjr/patternproof-cloud/tree/35fe8450da85e2f61e4ffe0c5eb88ddf62d29123). This portfolio documents that implementation; no live cloud endpoint is required to review it.
