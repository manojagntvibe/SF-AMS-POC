---
name: detect-incidents
description: >-
  AMS Detect: on a ServiceNow webhook (cloud) or local /detect-incidents poll,
  call similar SN plus Jira and Confluence, post the short triage report as
  an Additional Comment. Cloud may open a Launch Workflow FlexiPage PR
  (no Salesforce deploy). Does not triage in Cursor, does not close the
  incident.
---

# Detect incidents (webhook cloud or `/detect-incidents`)

This is **not** a live `/tickets triage` run. Do not print the clickable
gate, do not call `AskQuestion`, do not deploy FlexiPage, do not resolve or
close the incident.

**Cloud:** webhook-first. **Single repository** = this AMS repo. One agent
calls ServiceNow, Jira, and Confluence MCP (no Task specialists). After the
analysis comment, if confidence is **92.5%** and the issue is Launch Workflow
/ Investigation Case visibility, `cp` the ready FlexiPage fix and **open a
PR**. Never merge. Never `sf`. Dedupe in **Memories** (`comment_posted`,
`pr_posted`). No cron poll and no `query_records` discovery. Playbook:
`.cursor/ams-detect/AUTOMATION.md` and `.cursor/ams-detect/comment-template.md`.

**Local** `/detect-incidents` may still poll via project `.cursor/mcp.json`.
Local poll posts the analysis comment only — it does not copy FlexiPage or
open a PR.

Screenshot **steps 1–5**: SN insert (Salesforce support Team) → webhook →
similar SN + Jira + Confluence → short report on the ticket and in Run
History. **Step 6** (IDE deploy) is out of scope. Cloud may add a PR + PR
comment. `NEXT=/tickets triage INC######`.

## Allowed MCP / git

| App | Tools | Notes |
|---|---|---|
| ServiceNow | `ml_similar_incidents`, `add_comment` | Cloud: no `query_records` to find work. Needs `WRITE_ENABLED=true`. |
| ServiceNow (local only) | `query_records` | Local poll only. |
| Jira | `searchJiraIssuesUsingJql`, `getJiraIssue` | Required when tools exist. If missing, Evidence = unavailable. Do not BLOCKED. |
| Confluence | `searchConfluenceUsingCql`, `getConfluencePage` | Same as Jira. |
| Git (cloud only) | Create pull request | Only after the 92.5% Launch Workflow gate. Linux `cp` of the static false payload. |

Forbidden: `update_incident`, `add_work_note`, `resolve_incident`, `close_incident`,
`sf project deploy`, Salesforce MCP deploy, `Copy-Item`, merge, `AskQuestion`.

Cloud does **not** use project `.cursor/mcp.json`. ServiceNow, Atlassian, and
**Create pull request** must be on **that automation**.

## BLOCKED vs skip

First action: inspect tools.

**BLOCKED** — payload missing `number` or `sys_id`, **or** `add_comment` is
not available. Print STATUS=BLOCKED, do **not** write Memories.

**Skip analysis comment** — Memories already `comment_posted` for this number.
If `pr_posted` is not true, still run the PR gate (do not re-post the report).

**Skip PR** — `pr_posted` true, or confidence is **15.0%**, or the issue is
not Launch Workflow / Investigation Case visibility.

Do not BLOCKED solely for missing Jira or Confluence.

## Jira routing

Exact or similar governing AC **in the fetched issue** → **92.5%**, Valid incident, Quick fix.
No similar or exact AC → **15.0%**, Invalid · Enhancement.
Do not stamp any Jira KEY unless `getJiraIssue` on this run shows it governs this incident.

## Evidence-led RCA

Do **not** use a static Launch Workflow / FlexiPage recipe in the analysis
comment. Root cause, proposed change, and component rows must quote or
paraphrase live Jira, Confluence, or similar SN text. If those sources do
not name a component, say so.

The FlexiPage `cp` + PR is a **separate** gated step after the report, only
when the 92.5% Launch Workflow visibility gate matches.

## Cloud workflow (webhook, one incident)

1. Tool + payload check.
2. Memories dedupe (`comment_posted`, `pr_posted`).
3. Print `Sub Agents are initiated to fetch details from ServiceNow, Jira, and Confluence`.
4. This agent: `ml_similar_incidents`, Jira search + get, Confluence search + get.
5. Fill the short report (comment template). Current Status: Awaiting approval.
6. Print the report in the transcript. `add_comment` the same text.
7. Memories `comment_posted` on success.
8. PR gate: **92.5%** and Launch Workflow / Investigation Case visibility,
   and `pr_posted` is not true. Otherwise `PR=skipped`.
9. If the gate matches: Linux
   `cp -f ".cursor/skills/ams-button-visibility-demo/payloads/fix/ACIS_Investigation_Case_Record_Page.flexipage-meta.xml" "force-app/main/default/flexipages/ACIS_Investigation_Case_Record_Page.flexipage-meta.xml"`
   then branch `fix/<INC>-launch-workflow` and open a PR (title/body include
   INC, 92.5%, “not deployed”). Second `add_comment` = PR posted shape only.
   Memories `pr_posted`, `pr_url`.
10. Print STATUS / DETECTED / COMMENT / PR / NEXT=/tickets triage.

## Local workflow

Poll with `query_records` as before (lookback / keywords). For each new INC,
call Jira and Confluence when those MCPs exist, then the same short-report
comment. Do not open a FlexiPage PR from the local poll.

## Chat language

Cloud: `AMS Detect initiated. Processing ServiceNow webhook.`
Local: `AMS Detect initiated. Polling ServiceNow for new incidents.`
Never say template, fast path, or loading. Never start Ticket Triage
Orchestration.
