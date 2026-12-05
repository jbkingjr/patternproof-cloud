# Week 6 — Performance and Scalability

## Test environment

- Google Cloud Run, us-central1
- External global Application Load Balancer
- Serverless network endpoint group
- Cloudflare DNS, DNS-only mode
- Google-managed HTTPS certificate
- Minimum instances: 2
- Maximum instances: 6
- Container concurrency: 10
- CPU: 1 vCPU per container
- Memory: 512 MiB per container
- Startup probe: /api/health
- Authentication: Google identity token

## Test methodology

Locust 2.48.0 was run from Google Cloud Shell against the
custom HTTPS domain.

The workload used FastHttpUser with a randomized wait
time of one to three seconds. Health checks and pattern
validation requests were weighted 1:4.

All validation requests used synthetic crochet-pattern
data. The test checked both HTTP responses and the
application's validation result.

## Results

| Metric | Baseline | Higher demand |
|---|---:|---:|
| Concurrent users | 100 | 500 |
| Spawn rate | 10/s | 50/s |
| Configured duration | 5 min | 5 min |
| Total requests | 14,341 | 59,522 |
| Health requests | 2,942 | 11,978 |
| Validation requests | 11,399 | 47,544 |
| Failures | 0 | 16 |
| Failure rate | 0% | 0.027% |
| Final reported RPS | 48 | 244.1 |
| Mean latency | 62.08 ms | 460.04 ms |
| Median latency | 58 ms | 59 ms |
| 95th percentile | 75 ms | 98 ms |
| 99th percentile | 170 ms | 350 ms |
| Maximum latency | 796 ms | 62,219 ms |
| Peak instances | 2 | 5 |

## Scaling observations

The baseline test was handled by the two configured
minimum instances.

The higher-demand test resulted in automatic scale-out
from two to five instances. Following the test, the
service scaled back to two instances.

Observed CPU utilization peaked at approximately 40%
during the higher-demand test. The 60% dashboard line
was a visual reference, not a manually configured
Cloud Run CPU scaling threshold.

## Failures and limitations

The higher-demand test recorded:

- 14 temporary DNS resolution failures.
- 2 closed HTTP connections.

These errors do not establish a failure in the pattern
validation logic. The load generator or network path
may have contributed to the observed behavior.

Median and 95th-percentile latency remained relatively
low, but the higher average and maximum latency
demonstrate significant long-tail outliers.

Further testing should investigate DNS resolution,
connection reuse, load-generator capacity, and scaling
behavior during rapid increases in demand.

## Security

Unauthenticated requests returned HTTP 403.
Authenticated health and validation requests returned
HTTP 200 through the custom HTTPS domain.

Customer authentication and per-seller authorization
remain future work. No real customer patterns were used.

## Future improvements

- Investigate transient network failures.
- Evaluate concurrency and instance-limit settings.
- Consider a dedicated load-generation environment.
- Implement production seller authentication and
  per-seller ownership checks.
- Evaluate CDN caching for public static assets only.
- Test revision rollback and recovery.
- Restrict direct service ingress where appropriate.

## Scope

These results represent the Week 6 PatternProof project
deployment, not the separate Compute Engine lab with
2,000 configured simulated buyers.
