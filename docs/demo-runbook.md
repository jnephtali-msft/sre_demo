# Azure SRE Agent — 20-minute demo runbook

This runbook drives the live "incident → SRE Agent investigates → approve
mitigation" demo for **sre-demo-app** running on Azure Container Apps in
**Canada Central** (`sre-agent-demo-cc-rg`, subscription `ME-jnephtali-1`).

## Topology at a glance

| Component | Value |
|---|---|
| Resource group (workloads) | `sre-agent-demo-cc-rg` (Canada Central) |
| Subscription | `ME-jnephtali-1` (`dcbef464-0dba-4b8a-b19b-06334d103352`) |
| Container App | `sre-demo-app` (Multiple revision mode, ingress port 8080) |
| Healthy baseline | latest CI/CD revision `sre-demo-app--git-<sha>` (image `ghcr.io/jnephtali-msft/sre_demo:<sha>`) |
| Alerts | `sre-demo-restart-alert` (Sev2), `sre-demo-no-replicas-alert` (Sev1) |
| Action group | `sre-demo-ag` |
| SRE Agent | `jarvis` in `rg_sre_demo` (**East US 2** — the agent only runs in Sweden Central / East US 2 / Australia East, but manages resources cross-region) |

> **One-time prerequisite:** in the Azure Portal, confirm the SRE Agent `jarvis`
> has **`sre-agent-demo-cc-rg` in its monitored scope**. The agent is a
> portal-managed preview resource and cannot be re-scoped from the CLI.

## Operator scripts

These live in the operator toolbox at `C:\Users\jnephtali\Dev\sre_demo\`
(they are *not* part of this app repo — they drive the demo, they don't ship):

| Script | When | What it does |
|---|---|---|
| `demo-break.ps1` | ~5 min BEFORE the demo | Deploys a crash-looping `broken<HHmm>` revision, shifts 100% traffic to it. Triggers the restart alert in ~5-7 min. |
| `demo-fix.ps1` | live, as the "approve mitigation" step | Rolls back 100% traffic to the latest healthy `--git-<sha>` revision and deactivates broken revisions. |

Both scripts pin subscription `ME-jnephtali-1` and target `sre-agent-demo-cc-rg`.
Prerequisite: signed in with `az login`.

## Run sheet

### T-10 min — deploy the current good build (optional)
If you want the freshest baseline, push to `main` (or run the **Build & Deploy**
workflow via `workflow_dispatch`). Confirm a new `sre-demo-app--git-<sha>`
revision goes healthy and serves HTTP 200 at `/healthz`.

### T-5 min — break it (off-screen)
```powershell
cd C:\Users\jnephtali\Dev\sre_demo
.\demo-break.ps1
```
Watch **Azure Portal → Monitor → Alerts**. Within ~5-7 minutes the restart
(Sev2) alert fires and the SRE Agent posts an investigation card.

### During the talk (the 20 minutes)
1. Show the app is down (browse the app URL — it times out / errors).
2. Walk through the **SRE Agent** detecting the incident, reading the knowledge
   base (`sre-demo-knowledge/`), and correlating the bad revision.
3. Show the agent's proposed mitigation (rollback to the prior healthy revision).
4. **Approve the mitigation** — run:
   ```powershell
   .\demo-fix.ps1
   ```
5. Confirm recovery: the app returns HTTP 200 and the agent marks the incident
   resolved.

### After
`demo-fix.ps1` already deactivates broken revisions. The environment is left
clean with the healthy git revision at 100% traffic.

## Story arc (Option A)

> A developer pushes a commit → CI/CD deploys it and it becomes the healthy
> baseline → a later bad revision crash-loops and takes the service down → the
> SRE Agent detects, investigates, and proposes a rollback → the operator
> approves → the service recovers to the last good **git** revision.

## Troubleshooting

| Symptom | Fix |
|---|---|
| `demo-fix.ps1` says "No healthy revision found" | Re-run the **Build & Deploy** workflow (push to `main` or `workflow_dispatch`) to deploy a good `--git-<sha>` revision, then retry. |
| Image pull fails after a few days | `GITHUB_TOKEN` registry creds are short-lived. Flip the GHCR package `jnephtali-msft/sre_demo` to **public** (repo → Packages → Package settings) for a durable setup. |
| Agent posts no card | Verify `jarvis` (East US 2) has `sre-agent-demo-cc-rg` in its monitored scope (portal). |
| Wrong subscription | Scripts pin `ME-jnephtali-1`; run `az account set --subscription ME-jnephtali-1` if needed. |
