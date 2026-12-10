# Security verification checklist

**PatternProof Cloud | Week 7 final verification**

Checked items describe configuration observed or behavior tested during the course. Unchecked items identify controls that were blocked, untested or outside the prototype's scope. A successful request is not proof of all effective permissions.

## Implemented and verified

- [x] Cloud Run deployed with `--no-allow-unauthenticated`.
- [x] No public invoker binding shown in service IAM policy (7.1 #5.3).
- [x] Direct unauthenticated health request denied with HTTP 403 (7.1 #5.1).
- [x] Direct authenticated health request returned HTTP 200 (7.1 #5.1).
- [x] Direct unauthenticated storage POST denied with HTTP 403 (7.1 #5.2).
- [x] Dedicated runtime service account attached to Cloud Run (7.1 #5.3, #11.1).
- [x] Runtime granted Storage Object Creator on the sample bucket, rather than a project-wide storage grant in the bootstrap script (7.1 #5.3).
- [x] Uniform bucket-level access enabled (7.1 #5.3).
- [x] Public access prevention enforced (7.1 #5.3).
- [x] Application uses attached identity through ADC, without a downloaded service-account key in the verified path (storage route and deployment configuration).
- [x] Authenticated storage write returned HTTP 200 / `created`; matching object independently listed (7.1 #5.2).
- [x] Storage test writes fixed synthetic content only, with unique object names (storage route; 7.1 #5.2).
- [x] Google-managed SSL certificate active (7.1 #3.3).
- [x] External HTTPS unauthenticated health request denied; authenticated request succeeded (7.1 #6.1).
- [x] Final revision reverified after rollback/restoration; anonymous health request denied, authenticated health and storage calls succeeded; both objects listed (7.1 #11.3).
- [x] Load balancer request logging enabled (7.1 #11.2); monitoring dashboard recreated (7.1 #4).
- [x] Temporary application resources and DNS record removed after evidence collection (7.1 #12.1–12.5). Active-resource inventory was empty for the listed resource classes; default Compute Engine service account retained. Soft-deleted data may remain during configured retention.

## Blocked, not independently tested, or planned

- [ ] **Blocked:** PatternProof-specific IAP enforcement and authorized/unauthorized IAP browser tests. API enabled; Cloud Run IAM policy modification denied (7.1 #9.1). IAP was demonstrated only in the separate Week 4 lab.
- [ ] **Previously blocked:** Direct GitHub-to-GCP WIF deployment. Authorized Cloud Shell fallback verified; WIF not retested in Week 7.
- [ ] **Not independently tested:** Effective runtime denial of object reads/deletes and full IAM inheritance review. Project administrative bucket bindings were observed.
- [ ] **Not independently tested:** Authenticated user with no invocation authorization; anonymous denial was tested instead.
- [ ] **Not implemented:** Seller sign-in, per-seller ownership tests and persistent customer data isolation.
- [ ] **Not implemented:** Direct-ingress restriction and HTTP-to-HTTPS redirection; both HTTP and HTTPS frontends existed. Never send authentication tokens over HTTP.
- [ ] **Not verified:** Customer retention/deletion policy enforcement, comprehensive audit-log coverage, security alerts and production input/abuse limits.

See [secure infrastructure report](README.md) and [governance policy](../03-governance-compliance/Governance_and_Compliance_Policy.pdf) for context and proposed safeguards.
