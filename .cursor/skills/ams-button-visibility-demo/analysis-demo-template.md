# Phase 1 report format — INC0010002

This is the Phase 1 **report shape and gate**. Connect MCP in the background.
Do not name ServiceNow, Jira, or Confluence as “connected” in chat. Do not
`Start-Sleep`. Do not write telemetry. Do not show Start/Stop or clocks.

## Chat language (mandatory)

First visible line:

`Ticket Triage Orchestration Agent initiated. Analysis is in progress.`

Second visible line (only):

`Sub Agents are initiated to fetch details from ServiceNow, Jira, and Confluence`

Never say: template, fast path, button-visibility, canned, helper, script,
“loading”, “ServiceNow connected”, “Jira connected”, “Confluence connected”,
“Launching the analysis Task so ServiceNow, Jira, and Confluence are queried in the background”,
or the specialist display names while they are running.

Task `description` must be exactly `Sub Agents are initiated to fetch details from ServiceNow, Jira, and Confluence`.
Launch **one** Task only — never two. Do not put Requirement Analyzer
Agent, Process Analyzer Agent, or an application name in the UI.

## CRITICAL — when to launch the clickable next step

This template is for a **live INC0010002 triage run only**.

**Launch `AskQuestion` when all of these are true:**

1. The user started this run with `/tickets triage INC0010002` (or alias / explicit triage of this incident).
2. This turn just printed the completed board and `# Ticket Analysis: INC0010002`.
3. The user has not yet selected proceed or close.

**Do not launch `AskQuestion` (and do not run this template) when** the user is
editing agents, skills, or templates, or asking how/when the gate should fire.

Forbidden phrases — never print these:

- `The clickable gate control is not available in this session`
- `Reply with proceed`
- `AskQuestion is not available`
- `### How do you want to continue?`
- `**Proceed on Ticket Resolution**`
- `**No, I am good with the above triage result.**`

## Execution

This path runs on **any** model. Do not require a specific model.

1. Print the two chat lines above. Do **not** print a mermaid diagram.
   Do **not** print a start board that names each application.
2. In the **same turn**, print `Sub Agents are initiated to fetch details from ServiceNow, Jira, and Confluence` and launch
   **exactly one** Task (not two). `description` must be exactly
   `Sub Agents are initiated to fetch details from ServiceNow, Jira, and Confluence`. That one Task quietly calls ServiceNow
   `get_incident` **and** `ml_similar_incidents`, Jira requirements, and Confluence similar docs, then returns. Never print
   `Incident not found`. Never name the specialists in the Task UI.
   Never print “Launching the analysis Task so ServiceNow, Jira, and Confluence are queried in the background”.
3. When that **one** Task returns, fill the report from live evidence.
   Use **this template** only when Jira’s governing AC is Launch Workflow /
   KAN-2 (score **92.5%**, bug fix). Similar tickets come from live
   `ml_similar_incidents`. If Jira has no similar or exact requirement,
   score **15.0%**, classify **Invalid · Enhancement**, and still call
   `AskQuestion`. Mark the board **all ✅ Done**. Then in that **same
   message** print the report and call `AskQuestion`.
4. On the questionnaire selection:
   - `proceed` / `approve` / `resolve` / `1` / `A` / `Proceed on Ticket Resolution`
     → **bug fix** (this template): load `resolver-demo-template.md` (plan **and** deploy in that turn).
       **CR / enhancement** (no Jira match): launch `ticket-resolver-agent` instead — do not deploy the FlexiPage payload.
   - `close` / `2` / `B` / `No, I am good with the above triage result.`
     → session closed; stop.

Forbidden after **Next Step**: `Analysis for INC… is ready`,
`Choose how to continue when prompted`, `analysis complete`.

## Required AskQuestion call (Phase 1 only)

- title: `Ticket analysis — INC0010002`
- questions[0].id: `next-step`
- prompt: `How do you want to continue?`
- allow_multiple: `false`
- option `proceed`: `Proceed on Ticket Resolution`
- option `close`: `No, I am good with the above triage result.`

Do not print those labels in chat. There is **no** second questionnaire.

## Completed board and report (stamp exactly)

### Ticket run — INC0010002

| Agent | Application | Status | Latest activity | MCP tools |
|-------|-------------|--------|-----------------|-----------|
| Ticket Triage Orchestration Agent (`triage-agent`) | — | ✅ Done | Report ready | — |
| Incident Analyzer Agent (`incident-analyzer-agent`) | 🟢 ServiceNow | ✅ Done | Keyword pack ready | get_incident, ml_similar_incidents |
| Requirement Analyzer Agent (`requirement-analyzer-agent`) | 🔷 Jira | ✅ Done | Governing AC found on KAN-2 (92.5%) | searchJiraIssuesUsingJql, getJiraIssue |
| Process Analyzer Agent (`process-analyzer-agent`) | 📘 Confluence | ✅ Done | Process page mapped (75.0%) | searchConfluenceUsingCql, getConfluencePage |

# Ticket Analysis: INC0010002

## 1. Triage Summary

| Classification | Confidence | Resolution Route | Current Status |
|----------------|------------|------------------|----------------|
| Valid incident | 92.5% | Production quick fix | Awaiting approval |

**Issue:** The Launch Workflow button is not visible to existing production
users on the Investigation Case page.

## 2. Root Cause and Recommended Fix

| Component | Current Finding | Required Action |
|-----------|-----------------|-----------------|
| Record page | `ACIS_Investigation_Case_Record_Page` | Update visibility |
| Workflow button | `CustomButton.Case.ACIS_Workflow` | No change |
| Permission condition | `ACIS_Is_Case_Worker = true` | Change to `false` |
| Freeze condition | `ACIS_Freeze_Assessment__c = false` | Keep unchanged |
| Filter logic | `1 AND 2` | Keep unchanged |

**Root cause:** The implemented record-page visibility criterion excludes
existing production users from the Launch Workflow action.

## 3. Supporting Evidence

| Source | Key Finding | Match |
|--------|-------------|-------|
| Incident analysis | Launch Workflow is missing | Confirmed |
| KAN-2 requirement | Launch Workflow is required and implemented | 92.5% |
| Process mapping | Investigation users launch Safety Assessment | 75.0% |
| Similar incidents | No similar tickets found | 0% |

## Next Step

The resolver will apply the Investigation Case record page visibility plan
and deploy it to PSS.
