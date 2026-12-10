# 04 · Secure Infrastructure Setup

**PatternProof Cloud | IT 360 final project | James King | Week 7**

## Overview

PatternProof Cloud demonstrates secure interaction between two managed Google Cloud services: a private-invocation Cloud Run application and a nonpublic Cloud Storage bucket. Week 5 introduced a dedicated runtime service account and a storage smoke-test endpoint. Week 7 recreated the infrastructure in a fresh Vocareum project, verified both authentication boundaries, and repeated the storage write through the external HTTPS load balancer after the final revision was restored.

This is a synthetic-data demonstration, not a real customer upload or multi-tenant storage workflow. The final application and infrastructure were verified before cleanup; the temporary cloud resources are no longer running.

## Authentication and authorization flow

![Verified authentication and service-to-service authorization flow](authentication-flow.png)

*Figure 1. Two distinct security boundaries. Cloud Run authenticates and authorizes incoming invocation; Cloud Storage evaluates the attached workload identity's permissions independently. The direct Cloud Run HTTPS route remains reachable with authorized credentials. IAP was not enabled.*

1. An authorized tester obtains a short-lived Google identity token using the authenticated Cloud Shell session and supplies it in the HTTPS Authorization header. The request may arrive through the external load balancer or directly at the Cloud Run HTTPS endpoint.
2. Cloud Run applies its invocation authorization. Requests without a token returned HTTP 403 in both paths; an authenticated health request returned HTTP 200. The service IAM policy displayed no public invoker binding. The temporary user's effective access includes project-level permissions; an empty service-level policy does not mean nobody can invoke the service.
3. When the authenticated tester calls `POST /api/storage-smoke-test`, the application creates a predefined synthetic JSON pattern. It obtains the target bucket from `PATTERNPROOF_BUCKET` and assigns the object a unique UUID-based name under `week5-tests/`.
4. The Google Cloud Storage client (`new Storage()`) uses Application Default Credentials (ADC) from the attached `patternproof-runtime` identity. The caller's ID token is not forwarded to Storage. No downloadable service-account key is needed for this implementation.
5. Cloud Storage evaluates the runtime identity's bucket-level `roles/storage.objectCreator` grant. The successful write returns `status: created`, the bucket name and object path. A separate operator-side bucket listing independently verifies that the object exists; it does not demonstrate read access by the application identity.

## Implemented configuration

| Resource / setting | Verified final configuration |
|---|---|
| Cloud Run | `patternproof-cloud`, `us-central1`; authenticated invocation; final revision `patternproof-cloud-00002-g88` |
| Runtime identity | `patternproof-runtime@<PROJECT_ID>.iam.gserviceaccount.com` |
| Storage | `gs://patternproof-<PROJECT_ID>-samples`, regional `us-central1` |
| Bucket access | Uniform bucket-level access enabled; public access prevention enforced |
| Runtime IAM | `roles/storage.objectCreator` on the specific sample bucket |
| Application configuration | `PATTERNPROOF_BUCKET` environment variable (bucket name, not a credential) |
| Transport | Active Google-managed TLS certificate on the custom domain; authenticated requests use HTTPS |
| Deployment | Operator-authenticated Cloud Shell; no downloaded service-account key used |
| Administrative access | Project owner/editor/viewer legacy storage bindings remain in the observed bucket policy; not equivalent to the runtime identity's intended scope |

![Final IAM, dedicated identity and bucket security configuration](../evidence/security/week7-05-runtime-and-bucket-iam.png)

*Figure 2. Week 7 runtime identity and bucket policy (7.1 #5.3). The output shows uniform bucket-level access, enforced public access prevention, the bucket-scoped Object Creator grant and broader project administrative bindings. Effective runtime read/delete permissions were not independently tested.*

The [bootstrap script](../../scripts/bootstrap-gcp.sh) creates or checks the service account and bucket, enforces the bucket settings, and assigns the runtime role. The [deployment pipeline](../../deploy-pipeline.sh) attaches that identity and the bucket environment variable to Cloud Run. Relevant excerpts (noncontiguous):

```bash
gcloud storage buckets add-iam-policy-binding \
  "gs://$BUCKET" \
  --member="serviceAccount:$SA_EMAIL" \
  --role="roles/storage.objectCreator" \
  --quiet >/dev/null
```

```bash
  --service-account="${RUNTIME_SA}" \
  --update-env-vars="PATTERNPROOF_BUCKET=${BUCKET}" \
  --no-allow-unauthenticated \
```

The [storage endpoint](../../app/api/storage-smoke-test/route.ts) uses the Storage client and saves the synthetic object as JSON. It does not accept a customer file or implement user-specific ownership checks. Relevant excerpt:

```typescript
const storage = new Storage();

await storage.bucket(bucketName).file(objectName).save(
  JSON.stringify(sample, null, 2),
  {
    contentType: 'application/json',
    resumable: false
  }
);
```

## Security verification results

| Test | Observed result | Evidence |
|---|---|---|
| Direct health endpoint, no token | HTTP 403 | 7.1 #5.1 |
| Direct health endpoint, authenticated | HTTP 200; `status: ok` | 7.1 #5.1 |
| Direct storage POST, no token | HTTP 403 | 7.1 #5.2 |
| Direct storage POST, authenticated | HTTP 200; `status: created` | 7.1 #5.2 |
| Independent storage listing | Matching unique JSON object found | 7.1 #5.2 |
| Custom HTTPS health endpoint, no token | HTTP 403 | 7.1 #6.1 |
| Custom HTTPS health endpoint, authenticated | HTTP 200 | 7.1 #6.1 |
| Final revision, external authenticated health | HTTP 200; `phase: week-7-final` | 7.1 #11.3 |
| Final revision, external unauthenticated health | HTTP 403 | 7.1 #11.3 |
| Final revision, external authenticated storage POST | HTTP 200; second synthetic object created | 7.1 #11.3 |
| Final independent storage listing | Both synthetic objects found | 7.1 #11.3 |

![Direct Cloud Run authentication results](../evidence/security/week7-05-direct-authentication.png)

*Figure 3. Direct Cloud Run health request: denied without a token and successful with authentication (7.1 #5.1).*

![Secure storage POST and independent object verification](../evidence/security/week7-05-storage-write-and-denial.png)

*Figure 4. Authenticated storage write, unauthenticated denial and independent bucket listing (7.1 #5.2). The object UUID in the response matches the listed object.*

![External HTTPS authentication results](../evidence/security/week7-06-https-authentication.png)

*Figure 5. External HTTPS endpoint enforces the same invocation boundary (7.1 #6.1).*

![Final application and secure storage smoke test](../evidence/security/week7-11-final-security-smoke-test.png)

*Figure 6. After rollback and restoration, the final revision continued to deny anonymous invocation, accept authorized requests and create a second synthetic JSON object (7.1 #11.3). Both objects were independently listed.*

Additional evidence: [active managed certificate](../evidence/security/week7-03-active-certificate.png) (7.1 #3.3) and [final runtime configuration](../evidence/security/week7-11-final-runtime-config.png) (7.1 #11.1).

## Reproduction procedure

These commands are documented for a future authorized reconstruction, not for an active deployment. First use the [verified deployment pipeline](../../deploy-pipeline.sh) and, if external HTTPS is required, the [load-balancer setup script](../../scripts/setup-load-balancer.sh). Confirm that the active project is authorized and the certificate is active before sending tokens to the custom domain.

```bash
PROJECT_ID="$(gcloud config get-value project)"
SERVICE_URL="$(gcloud run services describe patternproof-cloud \
  --region=us-central1 --format='value(status.url)')"

# Anonymous request: expected HTTP 403.
curl -sS -o /dev/null -w 'HTTP Status: %{http_code}\n' \
  -X POST "$SERVICE_URL/api/storage-smoke-test"

# Authenticated request: expected HTTP 200 and status: created.
curl -sS -w '\nHTTP Status: %{http_code}\n' \
  -X POST \
  -H "Authorization: Bearer $(gcloud auth print-identity-token)" \
  "$SERVICE_URL/api/storage-smoke-test"

# Independently verify the returned object with the authorized operator.
gcloud storage ls --recursive "gs://patternproof-${PROJECT_ID}-samples/"
```

Inspect the Cloud Run runtime identity and service IAM policy, and the sample bucket settings and IAM policy, using `gcloud run services describe`, `gcloud run services get-iam-policy`, `gcloud storage buckets describe` and `gcloud storage buckets get-iam-policy`. Do not print or commit identity tokens. The authenticated POST creates a synthetic object; use only an authorized test project.

## Security checklist, constraints and production requirements

The [security verification checklist](security-checklist.md) separates implemented controls, verified behavior, untested negative tests, and blocked or planned controls.

The Week 4 Timesheet GKE lab demonstrated IAP and revealed an alternate public ingress path. In Week 7, the IAP API was enabled, but the Cloud Run console denied permission to change service IAM policies. [The recorded restriction](../evidence/security/week7-09-iap-permission-restriction.png) supports this limitation. No elevated access was requested and the verified Cloud Run IAM model was retained. Direct access with authorized credentials still works; this is not an IAP-protected or load-balancer-only service. See the [governance policy](../03-governance-compliance/Governance_and_Compliance_Policy.pdf) for the proposed production access model.

Before real seller data can be accepted, implement customer authentication, per-seller ownership checks, private customer storage isolation, appropriate retention and deletion controls, and input limits. Test cross-account access, runtime read/delete denial, effective IAM and alternate ingress paths. Restrict direct ingress where appropriate, configure HTTP-to-HTTPS redirection, and verify audit logging and alerting. Do not interpret the observed 403 responses as proof that every unauthorized action is blocked. The Object Creator grant is narrowly scoped by design, but other effective grants were not exhaustively evaluated.

The Week 5 Compute Engine-to-BigQuery lab demonstrated attached workload identity without downloaded keys; PatternProof applies the same principle to Cloud Run and Storage. Those were separate deployments. The course prototype's verification supports the security architecture without implying that a commercial production service is ready for launch.

**Implementation sources:** [final verified source snapshot](https://github.com/jbkingjr/patternproof-cloud/tree/35fe8450da85e2f61e4ffe0c5eb88ddf62d29123); submitted Week 4–6 team reports; actual Week 7 screenshots referenced above. Historical resource identifiers are retained where useful for matching evidence; the original files are kept separately. No credentials are included in these selected screenshots.
