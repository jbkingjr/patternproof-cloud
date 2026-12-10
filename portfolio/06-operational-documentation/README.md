# 06 · Operational documentation

**PatternProof Cloud | IT 360 final project | James King | Week 7**

These runbooks preserve the verified Week 7 procedures for rebuilding, testing, recovering and removing the temporary demonstration environment. They supplement the five required components rather than repeat the architecture reports. The cloud environment and temporary DNS record have already been removed; these instructions are for a future authorized deployment.

| Runbook | Purpose |
|---|---|
| [Deployment guide](deployment-guide.md) | Reconstruct the application, load balancer, DNS and monitoring; verify readiness. |
| [Troubleshooting guide](troubleshooting-guide.md) | Diagnose the blockers observed during the project without weakening security. |
| [Rollback guide](rollback-guide.md) | Return traffic to a known-good revision and restore the latest release. |
| [Cleanup guide](cleanup-guide.md) | Preserve evidence, remove dedicated resources, and verify teardown. |

**Operational boundary:** use synthetic data only, never commit authentication tokens, and never create or delete resources in a project without authorization. The scripts were verified in Week 7; these runbooks consolidate those procedures and are not evidence of a separate new deployment.
