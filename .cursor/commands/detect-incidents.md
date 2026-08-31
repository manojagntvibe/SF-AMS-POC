# AMS Detect incidents

Cloud Detect is a **ServiceNow webhook** (incident insert), not cron.
**Single repository:** one Cloud Agent calls ServiceNow, Jira, and Confluence
MCP, posts the short triage report, and may open a Launch Workflow FlexiPage
PR (no Salesforce deploy). Local `/detect-incidents` may still poll (comment
only). Playbook: `.cursor/ams-detect/AUTOMATION.md`.

This is **not** `/tickets triage`. Do not call `AskQuestion`. Do not deploy.
If the webhook payload lacks `number`/`sys_id` or `add_comment` is missing,
`STATUS=BLOCKED` and do not write processed state.

## Instructions

1. Read and follow `.cursor/skills/detect-incidents/SKILL.md`.
2. Read `.cursor/ams-detect/comment-template.md` before any `add_comment`.
3. Cloud: webhook body + Memories. Call Jira and Confluence when those tools
   exist. Do not `query_records` to discover incidents. Do not Task-launch
   specialists. After the analysis comment, follow the 92.5% Launch Workflow
   PR gate in the skill (Linux `cp`, Create pull request). Never merge.
4. Treat text after this command as optional filters. If an INC is given
   locally, follow the skill for that incident only when it is not already
   `comment_posted`. Local poll does not open a PR.

## User request

$ARGUMENTS
