# 02 · CI/CD Pipeline & Automated Deployment

**PatternProof Cloud | IT 360 final project | James King | Week 7**

## Overview

PatternProof Cloud uses Docker to package its Next.js/TypeScript application, GitHub Actions to check repository changes, and Google Cloud Build, Artifact Registry and Cloud Run to deliver a versioned container. The verified delivery process has two separate triggers: automatic continuous integration (CI) and a manually initiated, scripted cloud deployment. A successful CI run does not automatically deploy the application to Google Cloud.

![Verified CI and cloud deployment workflow](pipeline-architecture.png)

*Figure 1. The two verified delivery paths. The authorized operator initiates the cloud release; the remaining deployment stages run in sequence.*

## Continuous integration

The [CI workflow](../../.github/workflows/ci.yml) runs on pull requests and pushes to `main`. The `test-and-build` job runs on Ubuntu 24.04 with Node.js 22, installs dependencies, executes the six validator tests, builds the Next.js application, and verifies the Docker image build. The CI image is not pushed to a registry. Repository permissions for this workflow are read-only.

Relevant YAML excerpts from the verified configuration:

```yaml
on:
  pull_request:
  push:
    branches: [main]

permissions:
  contents: read
```

```yaml
      - run: npm install --no-audit --no-fund
      - name: Unit tests
        run: npm run test
      - name: Next.js build
        run: npm run build
      - name: Docker image build (does not push)
        run: docker build -t patternproof-cloud:ci .
```

The [Dockerfile](../../Dockerfile) uses a multi-stage Node.js 22 Alpine build. Its build stage also runs `npm run test && npm run build`; its runtime stage copies the standalone Next.js output and serves port 8080 as the non-root `node` user. This keeps build tools outside the runtime image. Dependencies are installed with `npm install`; a locked dependency installation and digest-pinned base image would further improve build reproducibility.

![GitHub Actions CI run 9 passed](../evidence/source-control/week7-10-ci-run-09.png)

*Figure 2. Week 7 CI run #9 passed in 56 seconds for commit `35fe845` (source screenshot 7.1 #10.2). See the [Actions history](https://github.com/jbkingjr/patternproof-cloud/actions) and [commit](https://github.com/jbkingjr/patternproof-cloud/commit/35fe8450da85e2f61e4ffe0c5eb88ddf62d29123).*

## Automated cloud release

The verified release starts from an authenticated Google Cloud Shell session in an authorized project:

```bash
bash deploy-pipeline.sh
```

| Stage | Implementation |
|---|---|
| 0 — Prepare resources | Discover active project; confirm project ID; enable APIs; check or create Artifact Registry, dedicated runtime identity and private sample bucket; set bucket-scoped IAM. |
| 1–2 — Build, test and publish | Submit source to Cloud Build. The Docker build runs tests and the production build, then publishes the timestamp-tagged image to Artifact Registry. |
| 3 — Deploy | Release the image to Cloud Run with authenticated invocation, the dedicated runtime identity, storage environment variable, startup probe and scaling configuration. |
| 4 — Verify | Obtain the service URL and issue an authenticated request to `/api/health`. A failed command stops the pipeline. |

The following excerpt is from [deploy-pipeline.sh](../../deploy-pipeline.sh):

```bash
bash scripts/bootstrap-gcp.sh

gcloud builds submit \
  --region="${REGION}" \
  --tag="${IMAGE}" \
  .
```

Cloud Run deployment uses one vCPU, 512 MiB memory, revision-level minimum two and maximum six instances, concurrency 10 and a startup probe on `/api/health`. The deployment command attaches `patternproof-runtime`, sets `PATTERNPROOF_BUCKET` and uses `--no-allow-unauthenticated`. The complete command and authenticated health check are in the linked script. No service-account key is required for the verified workflow.

## Fresh-environment verification and troubleshooting

Vocareum assigns temporary Google Cloud projects. In Week 7 the repository was cloned into a fresh environment and the pipeline was executed. The initial bootstrap completed successfully, but Cloud Build submission failed with `PERMISSION_DENIED`, citing `serviceusage.services.use`. The application build had not yet started.

![Initial Cloud Build permission error](../evidence/deployment/week7-01-initial-build-blocker.png)

*Figure 3. Initial deployment blocker (7.1 #1.1). The temporary account identifier is redacted.*

Read-only checks confirmed that Cloud Build was enabled, the active user could list builds and held the Editor role. On retry, bootstrap detected the existing repository, service account and bucket, reapplied the required bucket security settings, and the pipeline completed. All six application tests passed, the image was published, Cloud Run deployed and the authenticated health endpoint returned `status: ok`. No IAM permissions were changed between attempts. API initialization or permission propagation is a plausible explanation, but the exact cause was not established.

[View the successful retry test/build output](../evidence/deployment/week7-02-retry-tests.png) · [View the successful retry deployment output](../evidence/deployment/week7-02-retry-deployment.png) (both excerpts from 7.1 #1.2).

The existing-resource checks allowed recovery without deleting or manually rebuilding the resources that had already been provisioned. This verifies successful fresh-project reconstruction after an interrupted first attempt, rather than a guaranteed error-free first run.

A subsequent branding update changed the health identifier to `week-7-final`. The final revision deployed successfully in 2 minutes 12.413 seconds, with no changes to the application validation logic.

![Final deployment success and elapsed time](../evidence/deployment/week7-08-final-deployment.png)

*Figure 4. Successful final deployment and health verification (7.1 #8.1).*

## Revision rollback and recovery

Cloud Run retained the original and updated revisions. Traffic was switched to the original revision, verified through the external HTTPS endpoint, and restored to the latest revision without rebuilding the image or changing DNS or the load balancer.

| Operation | Revision | Observed result |
|---|---|---|
| Final deployment | `patternproof-cloud-00002-g88` | 100% traffic; `week-7-final`; HTTP 200 |
| Rollback | `patternproof-cloud-00001-h8t` | 100% traffic; `week-3-prototype`; HTTP 200; 18.898 seconds |
| Restore latest | `patternproof-cloud-00002-g88` | 100% traffic; `week-7-final`; HTTP 200; 17.802 seconds |

[Final revision evidence](../evidence/recovery/week7-08-final-revision.png) (7.1 #8.2; temporary account identifiers redacted).

![Original revision rollback and health check](../evidence/recovery/week7-08-rollback.png)

*Figure 5. Successful rollback (7.1 #8.3).*

![Latest revision restoration and health check](../evidence/recovery/week7-08-restoration.png)

*Figure 6. Successful restoration (7.1 #8.4). Execution times are command durations, not measured downtime. Continuous availability during the transition was not tested.*

## Tool choices, constraints and future improvements

The Week 2 Azure lab demonstrated an automatic GitHub-to-cloud release. Week 3 GKE/Helm and Jenkins/Docker labs demonstrated alternative orchestration and CI approaches. For PatternProof, one managed HTTP container service does not justify running a Kubernetes cluster. Docker, GitHub Actions and Cloud Run were selected instead; Jenkins, GKE, Helm, Terraform and Ansible are not part of the verified PatternProof deployment path.

The planned GitHub-to-GCP Workload Identity Federation (WIF) setup was blocked in Week 3 by denial of `iam.workloadIdentityPools.create`. The authorized Cloud Shell path was used instead of introducing downloadable service-account keys. The WIF-dependent workflow remains a configuration alternative, not a verified deployment. Week 7 verified the existing fallback; WIF was not retested. In a permanent environment, the next step would be a narrowly authorized WIF identity, protected release approval, and a verified cloud deployment workflow using the same security and scaling configuration. Other improvements include a dependency lockfile and controlled retry handling for transient initialization failures, without automatically retrying permanent IAM denials.

## Repository configuration and evidence index

| File | Role |
|---|---|
| [.github/workflows/ci.yml](../../.github/workflows/ci.yml) | Verified GitHub Actions CI workflow |
| [Dockerfile](../../Dockerfile) | Container build and runtime configuration |
| [package.json](../../package.json) | Application dependencies and test/build scripts |
| [deploy-pipeline.sh](../../deploy-pipeline.sh) | Verified Cloud Shell release pipeline |
| [scripts/bootstrap-gcp.sh](../../scripts/bootstrap-gcp.sh) | Project-aware infrastructure and IAM bootstrap |
| [scripts/setup-load-balancer.sh](../../scripts/setup-load-balancer.sh) | Separately executed and verified load-balancer provisioning |
| [monitoring/week6-dashboard.json](../../monitoring/week6-dashboard.json) | Monitoring configuration reused in Week 7 |
| [scripts/cleanup-gcp.sh](../../scripts/cleanup-gcp.sh) | Verified teardown of named project resources |
| [.github/workflows/deploy-cloud-run.yml](../../.github/workflows/deploy-cloud-run.yml) | Historical WIF-dependent alternative; not the verified release path |
| [scripts/deploy-cloud-shell.sh](../../scripts/deploy-cloud-shell.sh) | Historical Week 3 deployment alternative |
| [docs/DECISIONS.md](../../docs/DECISIONS.md) | Architecture decision history |

**Implementation record:** [35fe845](https://github.com/jbkingjr/patternproof-cloud/tree/35fe8450da85e2f61e4ffe0c5eb88ddf62d29123) is the final application and performance-evidence commit verified in Week 7. The earlier release and performance commits remain in repository history. The temporary cloud infrastructure was removed after testing; the source, configuration and evidence remain available for review and reconstruction. Screenshots are actual test evidence; selected crops and account-identifier redactions are used for public sharing.

Historical basis: submitted Week 2, 3, 5 and 6 Team Project Reports; Week 7 deployment, source-control and rollback evidence. The submitted reports are retained privately rather than duplicated in the public repository.
