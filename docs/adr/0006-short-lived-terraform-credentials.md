# 6. Use aws login and an assumed role for Terraform, not static keys

Date: 2026-12-23
Status: Accepted. Supersedes ADR-0004.

## Context
ADR-0004 created the IAM user `terraform-cli` with `AdministratorAccess` and an
access key stored on my laptop. The key never expired, so anyone who copied it
would have controlled the whole account until I noticed. I wanted this fixed
before L2.1, because that stage gives an attacker something worth reaching: a
load balancer, servers and a database.
Options: (a) IAM Identity Center, (b) assume a role but keep a static key to
start from, (c) sign in with `aws login`, then assume a role.

## Decision
Use (c). I sign in through the browser with a password and MFA, which gives the
CLI temporary credentials. Those can assume the role `terraform-deployer`, which
lasts one hour and only covers what Terraform needs to build L2.1 in Sydney.
Changes to `iam/` and `bootstrap/` are made by root, with MFA.

Identity Center is the usual choice in companies, but it needs AWS Organizations,
and the Free Tier Terms say a Free plan account that joins one can no longer use
its credits. Option (b) still leaves a key on disk.

## Consequences
- There is no AWS key on the laptop to steal. A stolen session still works for up
  to 12 hours: the role lasts one hour, but the CLI renews it while I'm signed in.
  So I sign out when I finish, and the runbook covers a lost laptop.
- The deployer role has no permission to create users, keys or roles, and can't
  write the state files of `iam/` or `bootstrap/`.
- More steps: I sign in before working, and any IAM change needs a root sign-in.
- AWS provider 5.x can't read `aws login` credentials, so Terraform gets them
  from the CLI through a `credential_process` profile.
- There is still an IAM user with a password to protect. Identity Center would
  remove it. Revisit when the credits are used up or expire (2027-07-31).
