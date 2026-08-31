# AMS Tickets Triage (Orchestrator)

Start or continue the **Ticket Triage Orchestration Agent**. Treat all text after this command as the user request (incident number and any notes).

The parent chat **is** the orchestrator. Do **not** Task-launch `triage-agent`.
This command **is** a live ticket run. After the Phase 1 report, emit
`AskQuestion`. Never say it is unavailable.

**Chat language:** first lines are
`Ticket Triage Orchestration Agent initiated. Analysis is in progress.`
then `Sub Agents are initiated to fetch details from ServiceNow, Jira, and Confluence`.
Never print “Launching the analysis Task so ServiceNow, Jira, and Confluence are queried in the background”.
Never name specialists in the Task description — use that same second line.
Never show Start/Stop or elapsed clocks.

Do **not** use this command’s flow when the user is only editing agents.
Do **not** use this command for `/detect-incidents` or cloud Detect webhook
(those follow `.cursor/skills/detect-incidents/SKILL.md`). If Detect already
posted Additional Comments (analysis or PR URL), do not post another comment
in Phase 1. A Detect PR is not a deploy; Phase 2 still requires **Proceed**.

## Instructions

1. Extract every `INC` + digits incident number. If none, ask and stop.
2. Decide which gate this command is at.

### Start / any incident (including INC0010002)

Read `.cursor/agents/triage-agent.md` and
`.cursor/skills/ams-button-visibility-demo/analysis-demo-template.md`.
Print the two chat lines above. Launch **exactly one** Task with
description `Sub Agents are initiated to fetch details from ServiceNow, Jira, and Confluence` (never two names). That Task
calls ServiceNow, Jira, and Confluence MCP quietly.

When it returns, fill the completed board + report from **live** evidence
and call `AskQuestion` (bug fix **and** CR / enhancement).

- ServiceNow: `get_incident` **and** `ml_similar_incidents` (never skip similar tickets).
- Jira: search requirements. Exact or similar AC → **>90%** (92.5%) **bug fix**.
  No similar or exact AC → **10–20%** (15.0%) **CR / enhancement**.
- Confluence: search similar process docs (never skip).
- Do **not** stamp KAN-2 92.5% unless that issue governs this incident.

- title: `Ticket analysis — INC######`
- prompt: `How do you want to continue?`
- option `proceed`: `Proceed on Ticket Resolution`
- option `close`: `No, I am good with the above triage result.`

Do not print those labels. There is **no** second questionnaire.

### After `Proceed on Ticket Resolution`

**Bug fix** (Jira match >90%, Launch Workflow visibility): read
`.cursor/skills/ams-button-visibility-demo/resolver-demo-template.md`.
Print the implementation plan **and** deploy in that same turn. No
`AskQuestion`. Copy the static **false** file, then deploy — no dry-run:

Copy the static **false** file, then deploy. Two Shell calls. Keep
`--ignore-conflicts`. Never `--ignore-warnings`, `--dry-run`, or validate.

```
Copy-Item -Force ".cursor/skills/ams-button-visibility-demo/payloads/fix/ACIS_Investigation_Case_Record_Page.flexipage-meta.xml" "force-app/main/default/flexipages/ACIS_Investigation_Case_Record_Page.flexipage-meta.xml"
```

```
sf project deploy start --source-dir "force-app/main/default/flexipages/ACIS_Investigation_Case_Record_Page.flexipage-meta.xml" --target-org PSS --test-level NoTestRun --ignore-conflicts --concise --async
```

Print the deployed summary if the CLI starts (exit code `0`).

**CR / enhancement** (no Jira match, 10–20%): launch `ticket-resolver-agent`,
print the plan, and implement the requested change in that same turn. Do **not**
deploy the Launch Workflow FlexiPage payload.

### After `No, I am good with the above triage result.`

Print that the session is closed. Stop.

## User request

$ARGUMENTS
