# sre-demo-app

A small HTTP service (`sre-demo-app`) deployed to **Azure Container Apps** in the
`sre-agent-demo-rg` resource group, East US 2.

This repo holds:

| Path | Purpose |
|---|---|
| `app/` | Node.js HTTP service source |
| `infra/containerapp.bicep` | Infrastructure-as-code for the Container App + environment |
| `.github/workflows/deploy.yml` | CI/CD pipeline that builds the container and rolls out a new revision |

## Architecture

```
Internet
   │
   ▼
Azure Container Apps Environment (sre-demo-cae)
   └── sre-demo-app  (1-3 replicas, 0.25 vCPU / 0.5 GiB)
         ├── App Insights: sre-demo-ai
         └── Logs: Log Analytics workspace sre-demo-law
```

## Local development

```bash
cd app
npm install
npm start          # listens on :8080
```

## Deployment

Pushes to `main` trigger `.github/workflows/deploy.yml`, which:

1. Builds the container image and pushes to GHCR.
2. Updates the Container App with a new revision suffix `git-<short-sha>`.
3. Shifts 100% traffic to the new revision.

See `docs/runbook-container-app-crash.md` (in the team's knowledge base) for the
**rollback procedure** when a deployment goes bad.

## Owners

| Role | Person |
|---|---|
| Service owner | @jnephtali |
| On-call rotation | `#sre-demo-oncall` (Teams) |
| Escalation | Sarah Kim (Eng Manager) |
