# sre-demo-app

A small HTTP service (`sre-demo-app`) deployed to **Azure Container Apps** in the
`sre-agent-demo-cc-rg` resource group, **Canada Central**.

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

1. Builds the container image and pushes to GHCR (`ghcr.io/jnephtali-msft/sre_demo:<sha>`).
2. Deploys a new Container App revision `git-<short-sha>` via Bicep into
   `sre-agent-demo-cc-rg` (subscription `ME-jnephtali-1`, Canada Central).
3. Shifts 100% traffic to the new revision and runs a `/healthz` smoke test.

The pipeline authenticates to Azure with the `AZURE_CREDENTIALS` secret (a service
principal scoped **Contributor on `sre-agent-demo-cc-rg`**) and pulls the private
GHCR image using the workflow's `GITHUB_TOKEN`.

See `docs/runbook-container-app-crash.md` (in the team's knowledge base) for the
**rollback procedure** when a deployment goes bad, or `docs/demo-runbook.md` in this
repo for the SRE Agent demo script.

## Owners

| Role | Person |
|---|---|
| Service owner | @jnephtali |
| On-call rotation | `#sre-demo-oncall` (Teams) |
| Escalation | Sarah Kim (Eng Manager) |
