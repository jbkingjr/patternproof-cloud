# Implementation and testing evidence

PatternProof Cloud | IT 360 final project | Weeks 6–7

This index contains selected screenshot evidence supporting the final portfolio. Some images are cropped or redacted to remove unnecessary temporary account identifiers or browser session information. Original captures remain with the project owner. The screenshots describe historical deployments; the temporary cloud resources and DNS record were removed after testing.

See the [CI/CD report](../02-cicd-pipeline/README.md), [governance policy](../03-governance-compliance/Governance_and_Compliance_Policy.pdf), [secure infrastructure report](../04-secure-infrastructure/README.md), [load balancing report](../05-load-balancing/README.md), [performance report](../05-load-balancing/performance-report.md), and [operational guides](../06-operational-documentation/README.md).

## Deployment and routing

| Original capture | Evidence | What it shows |
|---|---|---|
| 7.1 #1.1 | [week7 01 initial build blocker](deployment/week7-01-initial-build-blocker.png) | Bootstrap completed; initial Cloud Build submission denied. |
| 7.1 #1.2 (excerpt) | [week7 02 retry tests](deployment/week7-02-retry-tests.png) | Successful retry: six tests passed and container build progressed. |
| 7.1 #1.2 (excerpt) | [week7 02 retry deployment](deployment/week7-02-retry-deployment.png) | Successful retry: image published, service deployed and health verified. |
| 7.1 #2 | [week7 02 load balancer provisioning](deployment/week7-02-load-balancer-provisioning.png) | Automated external load balancer creation; 3m 35.309s. |
| 7.1 #3.1 | [week7 03 cloudflare dns](deployment/week7-03-cloudflare-dns.png) | DNS-only A record for the temporary custom domain. |
| 7.1 #4 | [week7 04 monitoring recreation](deployment/week7-04-monitoring-recreation.png) | Dashboard recreated from JSON; 1.764s. |
| 7.1 #8.1 | [week7 08 final deployment](deployment/week7-08-final-deployment.png) | Final revision deployment and healthy response; 2m 12.413s. |
| 7.1 #11.2 | [week7 11 load balancer config](deployment/week7-11-load-balancer-config.png) | Final backend, serverless NEG, forwarding rules, logging and active TLS certificate. |

## Security and identity

| Original capture | Evidence | What it shows |
|---|---|---|
| 7.1 #3.3 | [week7 03 active certificate](security/week7-03-active-certificate.png) | DNS resolution and active Google-managed certificate. |
| 7.1 #5.1 | [week7 05 direct authentication](security/week7-05-direct-authentication.png) | Direct Cloud Run health: unauthenticated 403; authenticated 200. |
| 7.1 #5.2 | [week7 05 storage write and denial](security/week7-05-storage-write-and-denial.png) | Authorized synthetic object creation and independent listing; anonymous POST denied. |
| 7.1 #5.3 | [week7 05 runtime and bucket iam](security/week7-05-runtime-and-bucket-iam.png) | Runtime identity, bucket security and bucket IAM policy. |
| 7.1 #6.1 | [week7 06 https authentication](security/week7-06-https-authentication.png) | External HTTPS health endpoint: 403 without token; 200 with token. |
| 7.1 #9.1 | [week7 09 iap permission restriction](security/week7-09-iap-permission-restriction.png) | Console denies Cloud Run IAM policy changes required for IAP. |
| 7.1 #11.1 | [week7 11 final runtime config](security/week7-11-final-runtime-config.png) | Final revision configuration, runtime identity, resource limits and startup probe. |
| 7.1 #11.3 | [week7 11 final security smoke test](security/week7-11-final-security-smoke-test.png) | Final release access checks and storage write; two objects independently listed. |

## Application verification

| Original capture | Evidence | What it shows |
|---|---|---|
| 7.1 #6.3 | [week7 original browser interface](application/week7-original-browser-interface.png) | Initial authenticated browser interface. |
| 7.1 #6.2.1 (excerpt) | [week7 valid api result](application/week7-valid-api-result.png) | Valid two-row sample returned pass and HTTP 200. |
| 7.1 #6.2.2 (excerpt) | [week7 invalid api result](application/week7-invalid-api-result.png) | Count mismatch and missing row returned needs-review and HTTP 200. |
| 7.1 #11.4.1 | [week7 final browser needs review](application/week7-final-browser-needs-review.png) | Final browser check: two rows, two identified issues. |
| 7.1 #11.4.2 | [week7 final browser pass](application/week7-final-browser-pass.png) | Final project branding; three rows checked, zero listed issues. |

## Performance and scaling — Week 6

| Original capture | Evidence | What it shows |
|---|---|---|
| 6.4 #6.4 | [baseline results](performance/week6/baseline-results.png) | 100-user baseline; 14,341 requests and zero failures. |
| 6.4 #6.7 | [high demand results](performance/week6/high-demand-results.png) | 500-user simulation; 59,522 requests and 16 failures. |
| 6.4 #7.2 | [baseline monitoring](performance/week6/baseline-monitoring.png) | Baseline demand with two instances. |
| 6.4 #7.4 | [autoscaling cycle](performance/week6/autoscaling-cycle.png) | Scale-out to five and return to two instances. |
| Week 6 failure details | [high demand failures](performance/week6/high-demand-failures.png) | 14 temporary DNS errors and two closed connections. |

## Performance and scaling — Week 7

| Original capture | Evidence | What it shows |
|---|---|---|
| 7.1 #7.1 | [headless results](performance/week7/headless-results.png) | Repeat headless simulation; 56,389 requests, ten DNS failures. |
| 7.1 #7.2 | [statistics and failures](performance/week7/statistics-and-failures.png) | Detailed statistics and failure categories from CSV output. |
| 7.1 #7.3.1 | [scale out](performance/week7/scale-out.png) | Scale-out from two to four instances. |
| 7.1 #7.3.2 | [autoscaling cycle](performance/week7/autoscaling-cycle.png) | Complete observed scale-out and scale-in cycle (2 → 4 → 3 → 2). |

## Revision recovery

| Original capture | Evidence | What it shows |
|---|---|---|
| 7.1 #8.2 | [week7 08 final revision](recovery/week7-08-final-revision.png) | Two revisions; final revision serves 100% of traffic and returns HTTP 200. |
| 7.1 #8.3 | [week7 08 rollback](recovery/week7-08-rollback.png) | Rollback to original revision; health 200; command elapsed 18.898s. |
| 7.1 #8.4 | [week7 08 restoration](recovery/week7-08-restoration.png) | Restore latest revision; health 200; command elapsed 17.802s. |

## Source control

| Original capture | Evidence | What it shows |
|---|---|---|
| 7.1 #10.2 | [week7 10 ci run 09](source-control/week7-10-ci-run-09.png) | Commit 35fe845: CI run #9 passed in 56s. |

## Cleanup

| Original capture | Evidence | What it shows |
|---|---|---|
| 7.1 #12.3 | [week7 12 final inventory](cleanup/week7-12-final-inventory.png) | No active resources in the listed categories; default Compute service account retained. |
| 7.1 #12.4 | [week7 12 dns deletion confirmation](cleanup/week7-12-dns-deletion-confirmation.png) | Confirmation dialog identifies the temporary DNS record selected for deletion. |
| 7.1 #12.5 | [week7 12 dns removal verification](cleanup/week7-12-dns-removal-verification.png) | Search for patternproof returns no matching records after deletion. |

## Machine-readable performance evidence

The following four CSV files are already tracked in the repository under `portfolio/evidence/performance/week7/` (commit `35fe845`). They are not duplicated in this supplemental upload package.

- [week7_stats.csv](performance/week7/week7_stats.csv)
- [week7_failures.csv](performance/week7/week7_failures.csv)
- [week7_stats_history.csv](performance/week7/week7_stats_history.csv)
- [week7_exceptions.csv](performance/week7/week7_exceptions.csv)

The Week 7 HTML Locust export was retained locally during testing but is not included in the public repository. The CSV files and screenshots are the submitted evidence.

The screenshots and results establish prototype behavior under the tested conditions; they do not establish production availability or customer-level authorization.
