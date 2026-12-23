# Runbook — aws-infra

<!-- Written so someone else could be on call for this. Commands copy-pasteable. -->

## Prerequisites
-

## Deploy
```bash
```

## Verify it's healthy
```bash
```
Expected: <!-- what "good" looks like -->

## Common tasks
<!-- e.g. roll out a new version, roll back, rotate a credential. -->
### <task>
```bash
```

## Break it on purpose
<!-- Failure drills: what you did, what you expected, what actually happened. -->
| Drill | Expected | Observed | Fix / follow-up |
|---|---|---|---|
| | | | |

## Recover
<!-- Step-by-step for each failure mode above. -->

## Alerts
| Alert | Meaning | First action |
|---|---|---|
| | | |

## Known issues / war stories
<!-- Real snags hit while building, and the fix. Great interview material. -->
-

## Laptop lost or stolen while signed in
The session can act as `terraform-deployer` for up to 12 hours. From another
device, sign in to the console as root (MFA):
1. IAM → Users → `terraform-cli` → attach the AWS policy `AWSDenyAll`. This blocks
   the user, including sessions that are already signed in.
2. IAM → Roles → `terraform-deployer` → Revoke sessions. This cuts off any role
   credentials already handed out.
3. CloudTrail → Event history: check what the user and the role did.
4. Reset the password and the MFA device, then remove `AWSDenyAll`.

Daily habit: `aws logout --profile signin` when finished, and lock the screen.
