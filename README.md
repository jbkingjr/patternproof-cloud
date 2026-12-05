# PatternProof Cloud

IT 360 Cloud DevOps Final Project

## Project Overview

PatternProof Cloud is a prototype quality-checking tool for
independent sellers of digital crochet patterns.

The application accepts structured JSON pattern samples and
checks for issues including missing rows, duplicate row
numbers, unsupported stitch tokens, and inconsistent
declared stitch counts.

The prototype uses defined validation rules. It does not
guarantee that a real crochet pattern is correct.

**Use synthetic samples only.**

## Current Status — Week 6

- Next.js and TypeScript application
- Automated unit tests and container builds
- GitHub Actions continuous integration
- Google Artifact Registry
- Authenticated Google Cloud Run deployment
- Dedicated runtime service account
- Private Cloud Storage integration
- Automated GCP infrastructure bootstrap
- External Application Load Balancer
- Serverless Network Endpoint Group
- Custom DNS routing through Cloudflare
- Google-managed HTTPS certificate
- Cloud Run autoscaling and startup health probe
- Authenticated Locust performance testing
- Cloud Monitoring dashboard

Customer authentication, per-seller authorization, and
production data isolation remain future work.

## Technology Stack

| Component | Technology |
|---|---|
| Application | Next.js, TypeScript, React |
| Container | Docker |
| Runtime | Google Cloud Run |
| Image registry | Artifact Registry |
| Storage | Google Cloud Storage |
| CI | GitHub Actions |
| Deployment | Google Cloud Shell |
| Load balancing | Google Cloud Application Load Balancer |
| DNS | Cloudflare |
| TLS | Google-managed SSL certificate |
| Monitoring | Google Cloud Monitoring |
| Load testing | Locust |

## Application Endpoints

- GET /api/health
- POST /api/validate
- POST /api/storage-smoke-test

Cloud Run invocation requires authentication in the
current demonstration environment.

## Local Development

Requires Node.js 22 or later.

    npm install
    npm run test
    npm run dev

Production build:

    npm run build
    npm start

Container build:

    docker build -t patternproof-cloud .
    docker run --rm -p 8080:8080 patternproof-cloud

## Repository Automation

| File | Purpose |
|---|---|
| deploy-pipeline.sh | Primary cloud deployment pipeline |
| scripts/bootstrap-gcp.sh | Provision required APIs, IAM, registry, and storage |
| scripts/setup-load-balancer.sh | Provision external load balancing and HTTPS |
| scripts/cleanup-gcp.sh | Remove temporary cloud resources |
| monitoring/week6-dashboard.json | Reusable monitoring configuration |
| tests/load/locustfile.py | Authenticated synthetic traffic simulation |
| tests/load/requirements.txt | Load-testing dependencies |
| docs/DECISIONS.md | Architectural decision history |
| docs/WEEK6-PERFORMANCE.md | Performance testing results |

The primary verified cloud deployment path is the
authenticated Cloud Shell deployment pipeline.

Earlier deployment alternatives remain in the repository
for historical reference and may not include the current
security and scaling configuration.

## Cloud Deployment

Use an authorized Google Cloud project. Vocareum project
IDs may change between sessions.

Clone the repository and run:

    bash deploy-pipeline.sh

The pipeline provisions required resources, builds the
container image, runs application tests during the build,
publishes the image, deploys Cloud Run, and verifies the
authenticated health endpoint.

To provision external load balancing in a fresh environment:

    bash scripts/setup-load-balancer.sh patternproof.emberpeakdev.com

Configure the Cloudflare DNS record using the IP address
returned by the script. Keep the DNS record in DNS-only
mode and verify that the managed SSL certificate is ACTIVE
before sending authenticated requests.

The consolidated load balancer script is based on the
successful Week 6 manual deployment. Full execution in a
fresh project remains a Week 7 verification task.

## Cloud Run Configuration

| Setting | Value |
|---|---|
| Region | us-central1 |
| Minimum instances | 2 |
| Maximum instances | 6 |
| Container concurrency | 10 |
| CPU | 1 vCPU |
| Memory | 512 MiB |
| Startup probe | /api/health |
| Invocation | Authenticated |

The two-instance minimum is intended for performance
demonstrations. A lower minimum should be considered for
idle environments to reduce costs.

## Monitoring

Recreate the Week 6 dashboard:

    gcloud monitoring dashboards create \
      --config-from-file=monitoring/week6-dashboard.json

The dashboard tracks:

- Container CPU utilization
- Container instance count
- Request rate
- Request latency

The 60% CPU reference line is not a manually configured
Cloud Run autoscaling threshold.

## Performance Testing

Install Locust in a Python virtual environment:

    cd tests/load
    python3 -m venv .venv
    source .venv/bin/activate
    pip install -r requirements.txt

Obtain a temporary Google identity token:

    export PATTERNPROOF_TOKEN="$(gcloud auth print-identity-token)"

Launch Locust:

    locust -f locustfile.py \
      --host=https://patternproof.emberpeakdev.com \
      --web-host=127.0.0.1 \
      --web-port=8080

Use Cloud Shell Web Preview to access the Locust interface.

Only run load tests against an authorized, active
PatternProof deployment.

### Week 6 Results

| Metric | Baseline | Higher demand |
|---|---:|---:|
| Concurrent users | 100 | 500 |
| Total requests | 14,341 | 59,522 |
| Failures | 0 | 16 |
| Failure rate | 0% | 0.027% |
| Median latency | 58 ms | 59 ms |
| Final reported RPS | 48 | 244.1 |
| Peak instances | 2 | 5 |

The higher-demand test demonstrated automatic scale-out
and subsequent scale-in. Transient DNS and connection
failures and long-tail latency require further investigation.

See docs/WEEK6-PERFORMANCE.md for detailed analysis.

## Security

- Cloud Run requires authenticated invocation.
- Application storage remains private.
- Runtime access uses a dedicated service account.
- Storage permissions follow least-privilege principles.
- Authentication tokens must never be committed.
- Authenticated requests must use HTTPS.
- Only synthetic pattern data is authorized for testing.

Infrastructure authentication does not replace customer
authentication or per-seller application authorization.

## Resource Cleanup

Save all required evidence before deleting resources.

    bash scripts/cleanup-gcp.sh

Review the active project and confirmation prompts carefully.

The script includes optional deletion of persistent resources.
Remove the temporary Cloudflare DNS record and project-specific
monitoring dashboard separately.

## Week 7 Objectives

- Verify complete deployment in a fresh GCP project.
- Verify the consolidated load balancer setup script.
- Confirm application functionality and security controls.
- Investigate performance outliers and transient failures.
- Evaluate revision rollback and recovery.
- Complete final architecture and operational documentation.
- Assemble the portfolio-ready project submission.

## Project Repository

https://github.com/jbkingjr/patternproof-cloud
