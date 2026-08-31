---
name: triage
description: >-
  Slash-command entry point for AMS ticket triage orchestration. Starts the
  Ticket Triage Orchestration Agent (triage-agent) for a ServiceNow incident
  (INC######), fans out to Incident Analyzer / Requirement Analyzer / Process
  Analyzer specialists via live MCP, prints a short report, and — only after
  confirmation on a bug fix or CR / enhancement — prints an implementation plan and
  implements in the same turn (Salesforce CLI deploy on the Launch Workflow bug-fix
  path). Use when the user runs
  /tickets triage (or /triage ticket) or asks to start triage.
disable-model-invocation: true
---

# /tickets triage — Start Ticket Triage Orchestration Agent

Human-triggered entry for the full AMS ticket run. Treat the user's message (including any text after `/tickets triage` or `/triage ticket`) as the request.

The parent chat **is** the orchestrator. Do not Task-launch `triage-agent` for the whole run.

## Instructions

1. Read and follow `.cursor/agents/triage-agent.md` as the **Ticket Triage
   Orchestration Agent**.
2. Launch **exactly one** Task with description `Sub Agents are initiated to fetch details from ServiceNow, Jira, and Confluence`.
   That Task must call ServiceNow `get_incident` **and** `ml_similar_incidents`, Jira requirements, and Confluence similar docs.
3. Extract every `INC` + digits incident number. If none, ask for it and stop.
4. If no analysis report exists yet, dispatch the one analysis Task (ServiceNow + Jira + Confluence). Never skip similar tickets.
5. Read-only on ServiceNow, Jira, Confluence, and Salesforce during analysis. Do not start `ticket-resolver-agent` until the engineer confirms at the questionnaire (bug fix **or** CR / enhancement).
6. **Jira requirement routing:** exact or similar AC → **>90%** (92.5%) **bug fix**. No similar or exact AC → **10–20%** (15.0%) **CR / enhancement**.
7. When Requirement Analyzer Agent finds an implemented exact/similar AC (**>90%**), classify as valid / bug fix. For Launch Workflow, print the static confirmation: the visibility criterion `ACIS_Is_Case_Worker` is marked **true** on the Investigation Case record page. Route as a production **quick fix**.
8. Print the short report, then **call `AskQuestion`**. Do not print the two option labels.
9. On **Proceed on Ticket Resolution** (or `proceed` / `approve` / `1` / `A`):
   - **Bug fix** (Jira >90%, Launch Workflow visibility): read `resolver-demo-template.md`. Print the plan and deploy in that same turn. Two Shell calls (keep `--ignore-conflicts`; never `--ignore-warnings`, `--dry-run`, or validate) as in `resolver-demo-template.md`.
   - **CR / enhancement** (no Jira match, 10–20%): launch `ticket-resolver-agent`, print the plan, and implement the requested change. Do not deploy the Launch Workflow FlexiPage payload.
   Do not call Salesforce MCP `deploy_metadata`. Do not write telemetry or git-push.
10. On **No, I am good with the above triage result.**, close the session.

## Detect handoff (do not start Detect from this skill)

If AMS Detect already posted Additional Comments on the incident (including
the short triage report with confidence %, and optionally a PR URL comment),
that comment is the **first review** for the caller. Do **not** `add_comment`
again during Phase 1. `/tickets triage` still implements after **Proceed on
Ticket Resolution** (Detect PR is not a deploy). Unclassified Detect patterns
never use the Launch Workflow FlexiPage payload.

`/detect-incidents` and cloud Detect (ServiceNow webhook, not cron) are a
different entry — follow `.cursor/skills/detect-incidents/SKILL.md`, not this
orchestrator.
