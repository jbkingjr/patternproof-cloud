# 05 · Load Balancing & Traffic Simulation

**PatternProof Cloud | IT 360 final project | James King | Week 7**

## Results at a glance

PatternProof Cloud was deployed behind a global external Application Load Balancer in Week 6, then rebuilt using the consolidated provisioning script in a fresh Vocareum project in Week 7. Three authenticated Locust simulations demonstrated that the service could handle sustained synthetic traffic and scale out and back in. Week 7 reproduced the 500-user workload: typical response times and failure rate improved, but the slowest requests became substantially worse. The recurring DNS failures remain unresolved.

| Metric | Week 6 baseline | Week 6 higher demand | Week 7 repeat |
|---|---:|---:|---:|
| Concurrent users | 100 | 500 | 500 |
| Total requests | 14,341 | 59,522 | 56,389 |
| Failures | 0 | 16 | 10 |
| Failure rate | 0% | 0.0269% | 0.0177% |
| Median latency | 58 ms | 59 ms | 50 ms |
| Mean latency | 62.08 ms | 460.04 ms | 594.06 ms |
| 95th percentile | 75 ms | 98 ms | 85 ms |
| 99th percentile | 170 ms | 350 ms | 1,900 ms |
| Peak observed instances | 2 | 5 | 4 |
| Final observed instances | 2 | 2 | 2 |

See the [detailed performance report](performance-report.md) for methodology, endpoint statistics, failure analysis, scaling observations, reproducibility commands, and raw evidence.

## Traffic routing and infrastructure

![Verified Week 7 network architecture](network-architecture.png)

*Figure 1. Cloudflare resolves the custom hostname; it does not proxy application traffic. The HTTPS frontend routes through a URL map, backend service and serverless NEG to a single Cloud Run service. Cloud Run manages its container instances. The direct authenticated service URL remains an alternate path.*

The custom domain `patternproof.emberpeakdev.com` pointed to a reserved global IPv4 address using a DNS-only Cloudflare A record. The Google-managed TLS certificate became ACTIVE. Requests to the custom HTTPS endpoint without credentials returned HTTP 403; authenticated health and pattern-validation requests returned HTTP 200. HTTP port 80 was provisioned but not configured to redirect to HTTPS; tokens were sent only over HTTPS.

| Resource | Verified configuration |
|---|---|
| Load balancer | Global external Application Load Balancer (`EXTERNAL_MANAGED`) |
| Frontend | Global IPv4; HTTP :80 and HTTPS :443 forwarding rules |
| Certificate | Google-managed `patternproof-ssl`, ACTIVE |
| Routing | `patternproof-map` → `patternproof-backend` → regional `patternproof-neg` |
| Backend | Serverless NEG targeting `patternproof-cloud` in `us-central1` |
| Request logging | Enabled; sample rate 1.0 |
| Runtime | One Cloud Run service; revision min 2, max 6; concurrency 10 |
| Resources | 1 vCPU, 512 MiB per container; `/api/health` startup probe |
| Monitoring | CPU utilization, instance count, request rate, request latency |

![Final load balancer, NEG, forwarding rules and certificate](../evidence/deployment/week7-11-load-balancer-config.png)

*Figure 2. Final configuration (7.1 #11.2). One backend service points to a serverless NEG. Multiple Cloud Run instances are not separately configured backend services.*

## Repeatable provisioning and scaling strategy

Week 6 required individual commands to configure the load balancer. In Week 7, [setup-load-balancer.sh](../../scripts/setup-load-balancer.sh) successfully created its GCP resources in **3m 35.309s**. DNS remained a manual step, followed by certificate provisioning and HTTPS verification. [The saved dashboard configuration](../../monitoring/week6-dashboard.json) recreated the four monitoring charts in **1.764s** (7.1 #4); the dashboard was subsequently renamed for Week 7.

The minimum of two instances kept capacity available during the tests; the configured maximum of six limited revision scale-out. Concurrency was set to ten. The observed peaks were five and four instances, respectively, during the two 500-user simulations. Both returned to two. The 60% dashboard line was a reference, not a configured Cloud Run autoscaling trigger. Cloud Run can scale based on demand, CPU and concurrency; the exact scaling decision for each instance was not isolated.

The prototype does not use a customer-facing CDN, multiple regions, or separately configured application backends. CDN caching is a future option for public static assets, not authenticated or private pattern responses.

## Implementation evidence and configuration

| Evidence | Location |
|---|---|
| Automated load balancer provisioning (7.1 #2) | [Execution output](../evidence/deployment/week7-02-load-balancer-provisioning.png) |
| Cloudflare DNS configuration (7.1 #3.1) | [DNS record](../evidence/deployment/week7-03-cloudflare-dns.png) |
| Active certificate (7.1 #3.3) | [Certificate verification](../evidence/security/week7-03-active-certificate.png) |
| Recreated monitoring dashboard (7.1 #4) | [Dashboard creation](../evidence/deployment/week7-04-monitoring-recreation.png) |
| Authenticated and unauthenticated HTTPS health checks (7.1 #6.1) | [Access test](../evidence/security/week7-06-https-authentication.png) |
| Final runtime configuration (7.1 #11.1) | [Cloud Run configuration](../evidence/security/week7-11-final-runtime-config.png) |
| Final load balancer configuration (7.1 #11.2) | [Routing and TLS](../evidence/deployment/week7-11-load-balancer-config.png) |
| Locust workloads and monitoring | [Performance report](performance-report.md) |

The [deployment pipeline](../../deploy-pipeline.sh), [bootstrap script](../../scripts/bootstrap-gcp.sh), [load balancer script](../../scripts/setup-load-balancer.sh), [Locust workload](../../tests/load/locustfile.py), and [dashboard JSON](../../monitoring/week6-dashboard.json) are the verified repository configurations. The temporary infrastructure was removed after evidence collection. The historical domain and service endpoints are not expected to be live.
