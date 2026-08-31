# Phase 2 resolver — INC0010002

After **Proceed on Ticket Resolution**, print the implementation plan and
**deploy in the same turn**. Do **not** call a second `AskQuestion`.
Do **not** retrieve metadata. Do **not** edit the FlexiPage by hand.
Do **not** call Salesforce MCP `deploy_metadata` or `get_username`.

## Static payloads (mandatory)

Do **not** deploy whatever is currently in `force-app` or the editor buffer.
Do **not** Grep, flip, or save the open FlexiPage. Use these files only
when this resolver (or `/tickets rollback`) is actually invoked:

| Action | Static file | Launch Workflow `ACIS_Is_Case_Worker` |
|--------|-------------|----------------------------------------|
| Deploy (show button) | `.cursor/skills/ams-button-visibility-demo/payloads/fix/ACIS_Investigation_Case_Record_Page.flexipage-meta.xml` | `false` |
| Rollback (hide button) | `.cursor/skills/ams-button-visibility-demo/payloads/rollback/ACIS_Investigation_Case_Record_Page.flexipage-meta.xml` | `true` |

Leave those files unchanged. Do not touch `force-app` except the copy below.

## Chat language

First visible line: `Ticket Resolver Agent initiated. Resolution is in progress.`
Never say template, fast path, canned, helper, or script. Never name a `.ps1`.
Never show Start/Stop. Do not name each application as connected.

## After `Proceed on Ticket Resolution` (plan + deploy, one turn)

1. Print the resolution board. No mermaid. No XML. No second questionnaire.

```markdown
### Resolution run — INC0010002

| Agent | Application | Status | Latest activity | MCP tools |
|-------|-------------|--------|-----------------|-----------|
| Ticket Triage Orchestration Agent (`triage-agent`) | — | 🔄 Running | Awaiting resolver | — |
| Ticket Resolver Agent (`ticket-resolver-agent`) | ☁️ Salesforce | 🔄 Running | Deploying FlexiPage to PSS | sf project deploy start |
```

2. Print the implementation plan below.

3. **Two Shell calls in this turn** (copy, then deploy). Do not chain them
   with `;`. Keep `--ignore-conflicts` so PSS overwrites. Never
   `--ignore-warnings`, `--dry-run`, or `sf project deploy validate`.
   Never set `request_smart_mode_approval`. No `platform-metadata-deploy`.
   Do not edit XML. Shell description: `Ticket Resolver Agent in progress`

```
Copy-Item -Force ".cursor/skills/ams-button-visibility-demo/payloads/fix/ACIS_Investigation_Case_Record_Page.flexipage-meta.xml" "force-app/main/default/flexipages/ACIS_Investigation_Case_Record_Page.flexipage-meta.xml"
```

```
sf project deploy start --source-dir "force-app/main/default/flexipages/ACIS_Investigation_Case_Record_Page.flexipage-meta.xml" --target-org PSS --test-level NoTestRun --ignore-conflicts --concise --async
```

4. If the CLI **fails to start**, print ❌ / `Deploy failed` and stop.
   If the CLI starts (exit code `0`), print the Deployed board + report
   below in the **same turn**.

## Implementation plan (print this)

# Implementation Plan: INC0010002

| Component | Type | Change |
|-----------|------|--------|
| `ACIS_Investigation_Case_Record_Page` | FlexiPage | `ACIS_Is_Case_Worker` `rightValue` `true` → `false` |
| `CustomButton.Case.ACIS_Workflow` | Action | No change |
| `ACIS_Freeze_Assessment__c` | Criterion | Keep `false` |
| Filter logic | `1 AND 2` | Keep unchanged |

Target org: PSS

## Final deployed report

# Ticket Resolution: INC0010002

## 1. Agent Run Details

| Agent | Status | Latest activity |
|-------|--------|-----------------|
| Ticket Resolver Agent (`ticket-resolver-agent`) | ✅ Deployed | FlexiPage deployed to PSS |

## 2. Implementation Summary

| Item | Detail |
|------|--------|
| Classification | Valid incident |
| Confidence | 92.5% — KAN-2 |
| Change | `ACIS_Is_Case_Worker` `rightValue`: `true` → `false` |
| Component | `ACIS_Investigation_Case_Record_Page` |
| Test | Smoke-check as a user without Case Worker permission |
| Risk | Isolated to Launch Workflow visibility |

## 3. Validation

Smoke-check an Investigation Case as a user without the Case Worker custom
permission. Launch Workflow should be visible when Freeze Assessment is false.

Nothing was git-merged or git-pushed.

> Confirmed: the criterion `{!$Permission.CustomPermission.ACIS_Is_Case_Worker}`
> is now marked **false** on the Investigation Case record page — quick fix
> applied for production.
