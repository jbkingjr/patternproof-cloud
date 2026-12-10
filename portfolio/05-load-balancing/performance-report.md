# Performance and scaling report

**PatternProof Cloud | IT 360 | Week 6 and Week 7 comparative tests**

## Findings and methodology

The baseline 100-user simulation completed without failures. Increasing demand to 500 users produced automatic scale-out in both weeks, with more than 99.97% of requests recorded as successful in each higher-demand run. The repeated workload did not eliminate DNS resolution errors or long-tail latency. These are request-level results, not a measured production availability or SLA guarantee.

All three simulations used Locust 2.48.0 from Google Cloud Shell against the authorized external HTTPS endpoint, with the same synthetic validation workload and revision scaling configuration. `FastHttpUser` waits one to three seconds between tasks. Health GET and pattern-validation POST tasks have relative weights of 1:4; validation responses are checked for a passing application result. All virtual users used a temporary Google identity token from the authorized lab account; they do not represent 500 distinct customer identities. No real customer patterns were used.

Week 6 used the Locust web UI; Week 7 used headless execution with CSV and HTML export. Week 7 ran from 04:22:50 to 04:27:51 UTC on December 8, 2026, with all 500 users spawned at 04:23:02. Both higher-demand tests used a 50-user-per-second ramp and configured five-minute duration; the 100-user baseline used 10 users per second and five minutes. The two higher-demand runs used different ephemeral cloud environments, so this is a repeat-workload comparison, not an isolated optimization experiment.

## Aggregate results

| Metric | Week 6: 100 | Week 6: 500 | Week 7: 500 |
|---|---:|---:|---:|
| Requests | 14,341 | 59,522 | 56,389 |
| GET /api/health | 2,942 | 11,978 | 11,424 |
| POST /api/validate | 11,399 | 47,544 | 44,965 |
| Successful requests | 14,341 | 59,506 | 56,379 |
| Failed requests | 0 | 16 | 10 |
| Failure rate | 0% | 0.0269% | 0.0177% |
| Median (p50) | 58 ms | 59 ms | 50 ms |
| Mean | 62.08 ms | 460.04 ms | 594.06 ms |
| p95 | 75 ms | 98 ms | 85 ms |
| p99 | 170 ms | 350 ms | 1,900 ms |
| Maximum | 796 ms | 62,219 ms | 113,834.56 ms |
| Final displayed RPS (UI) | 48 | 244.1 | — |
| Overall mean RPS (CSV) | — | — | 188.14 |
| Observed peak CPU | ~22% | ~40% | ~38% |
| Observed instance progression | 2 | 2 → 5 → 4 → 3 → 2 | 2 → 4 → 3 → 2 |

Failure rate = failed requests ÷ total requests × 100. Latencies are client-side Locust observations; reported CPU and instance counts are approximate dashboard observations. The final displayed Week 6 RPS values and Week 7 overall average are not directly equivalent throughput measurements.

![Week 6 baseline results](../evidence/performance/week6/baseline-results.png)

*Figure P1. Week 6 baseline (6.4 #6.4): 14,341 requests and no failures.*

![Week 6 500-user results](../evidence/performance/week6/high-demand-results.png)

*Figure P2. Week 6 higher-demand test (6.4 #6.7): 59,522 requests and 16 failures. The rounded UI failure percentage hides the nonzero count.*

![Week 7 headless results](../evidence/performance/week7/headless-results.png)

*Figure P3. Week 7 repeat (7.1 #7.1): 56,389 requests and ten temporary DNS failures.*

## Week 7 endpoint detail

| Endpoint | Requests | Failures | Median | Mean | p95 | p99 | Maximum |
|---|---:|---:|---:|---:|---:|---:|---:|
| GET /api/health | 11,424 | 2 | 50 ms | 649.58 ms | 86 ms | 2,000 ms | 111,721.49 ms |
| POST /api/validate | 44,965 | 8 | 51 ms | 579.95 ms | 85 ms | 1,800 ms | 113,834.56 ms |

The Week 7 run produced six fewer failures (37.5% fewer by count) and improved median and p95 latency by approximately 15% and 13%. However, mean latency increased by about 29%, p99 grew from 350 ms to 1.9 s, and the maximum reached about 114 seconds. The p99.9 was 101,000 ms in Week 7. The system responded quickly to most requests but the slowest fraction materially affected the average. The improvement in typical latency does not demonstrate a general performance improvement or establish the cause of the extreme outliers.

## Scaling and monitoring observations

The two-instance baseline remained stable during the 100-user test. Week 6 higher demand triggered observed scale-out from two to five instances, then scale-in to two. Week 7 peaked at four and returned to two. The six-instance configured maximum was not reached in either project test. Approximate peak CPU remained below the 60% visual dashboard reference; the exact scaling trigger was not measured.

![Week 6 baseline monitoring](../evidence/performance/week6/baseline-monitoring.png)

*Figure P4. Week 6 baseline monitoring (6.4 #7.2): stable two-instance count.*

![Week 6 autoscaling cycle](../evidence/performance/week6/autoscaling-cycle.png)

*Figure P5. Week 6 dashboard (6.4 #7.4): scale-out to five, followed by scale-in to two.*

![Week 7 autoscaling cycle](../evidence/performance/week7/autoscaling-cycle.png)

*Figure P6. Week 7 dashboard (7.1 #7.3.2): scale-out to four, then three and two. Cloud Monitoring's request rate and service-side latency are distinct from Locust's client-side measurements.*

## Failure analysis and next steps

| Observed failure | Week 6: 500 | Week 7: 500 |
|---|---:|---:|
| Temporary DNS resolution errors | 14 (1 GET, 13 POST) | 10 (2 GET, 8 POST) |
| Closed HTTP connections | 2 POST | 0 |
| Total | 16 | 10 |

![Week 6 failure details](../evidence/performance/week6/high-demand-failures.png)

*Figure P7. Week 6 Locust failure list.*

![Week 7 statistics and failure CSV output](../evidence/performance/week7/statistics-and-failures.png)

*Figure P8. Week 7 statistics and DNS error records (7.1 #7.2); local file-listing metadata omitted.*

All ten preliminary Week 7 DNS queries resolved the expected IP. Under concurrent load, temporary name resolution failures recurred. The client reported `gaierror(-3, 'Temporary failure in name resolution')`; these errors do not establish a fault in the pattern validator. Cloud Monitoring showed substantially lower service-side latency than the largest Locust observations, but its aggregated mean cannot be directly compared to client maximum or tail percentiles. Network path, DNS resolution, connection handling, and load-generator saturation are plausible contributors; none has been isolated as the root cause.

For the next iteration, use a dedicated load generator, record its CPU/memory and DNS behavior, correlate timestamps with load balancer request logs, and repeat controlled tests with one changed parameter at a time. Compare concurrency and instance-limit settings against latency, throughput, and cost. Test sustained workloads and failure recovery separately. Evaluate CDN delivery only for public static assets and consider multi-region deployment if business demand justifies it. Production readiness would also require seller authentication, per-seller ownership checks, ingress hardening, and the remaining governance controls. These are recommendations, not completed tests or optimizations.

## Reproduce the authorized test

With a freshly deployed authorized project, configured DNS, active TLS certificate, and working authenticated health endpoint, from the repository root:

```bash
python3 -m venv ~/patternproof-loadtest/.venv
source ~/patternproof-loadtest/.venv/bin/activate
pip install -r tests/load/requirements.txt
mkdir -p ~/patternproof-loadtest/results
export PATTERNPROOF_TOKEN="$(gcloud auth print-identity-token)"
locust -f tests/load/locustfile.py \
  --host=https://patternproof.emberpeakdev.com \
  --headless --users 500 --spawn-rate 50 --run-time 5m \
  --only-summary \
  --csv="$HOME/patternproof-loadtest/results/week7" \
  --html="$HOME/patternproof-loadtest/results/week7-report.html"
unset PATTERNPROOF_TOKEN
```

Run only against a deployment you own or are authorized to test. Do not commit tokens or send them over HTTP. Create the monitoring dashboard from the saved JSON, observe all four metrics before and after the test, and preserve results before cleanup. The historical environment is no longer running.

## Source evidence

- [Week 6 repository performance record](../../docs/WEEK6-PERFORMANCE.md)
- [Locust script](../../tests/load/locustfile.py) and [pinned dependency](../../tests/load/requirements.txt)
- [Monitoring dashboard JSON](../../monitoring/week6-dashboard.json)
- Week 7 committed raw CSV files: [statistics](../evidence/performance/week7/week7_stats.csv), [failures](../evidence/performance/week7/week7_failures.csv), [history](../evidence/performance/week7/week7_stats_history.csv), [exceptions](../evidence/performance/week7/week7_exceptions.csv). These are already in GitHub at commit `35fe845`; they are not regenerated or replaced by this documentation package.
- [Week 7 scale-out snapshot](../evidence/performance/week7/scale-out.png) (7.1 #7.3.1), before the later scale-in capture.

The separate Week 6 Compute Engine lab used managed instance groups, a traditional load balancer and a 2,000-simulated-buyer configuration. Its workload and results are not included in the PatternProof performance figures above. The project used managed Cloud Run replicas behind a serverless NEG rather than two independently configured application backend services.
