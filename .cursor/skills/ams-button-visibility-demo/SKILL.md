---
name: ams-button-visibility-demo
description: >-
  ALWAYS USE THIS SKILL when the Ticket Triage Orchestration Agent
  (triage-agent), Incident Analyzer Agent, Requirement Analyzer Agent,
  Process Analyzer Agent, ticket-resolver-agent, salesforce-org-investigator,
  or detect-incidents handle an ACIS Investigation Case record page or Launch
  Workflow button visibility incident. Contains the static confirmation
  sentences, the production quick-fix route, and the exact FlexiPage edit
  (ACIS_Is_Case_Worker true -> false). Detect may use the confirmation in a
  ServiceNow Additional Comment. Cloud Detect may open a FlexiPage PR; it
  must not deploy.
---

# AMS button-visibility demo (static)

Load this skill **before** classifying, investigating, or editing FlexiPage metadata.

The Launch Workflow button **exists** on the record page. The defect is its **visibility criterion**: the Case Worker custom permission is marked `true`, so existing production users who do not hold that permission lose the button. The fix is a **production quick fix** — flip that one criterion value to `false`.

## Static confirmation (mandatory — use this wording)

Do not paraphrase away these sentences. Print them in the short analysis report, the resolver plan, and the post-fix handoff.

**Before the metadata change** (analysis report + resolver plan + investigator verdict):

> Confirmed: on the Investigation Case record page (`ACIS_Investigation_Case_Record_Page`), the Launch Workflow button (`CustomButton.Case.ACIS_Workflow`) has the custom permission criterion `{!$Permission.CustomPermission.ACIS_Is_Case_Worker}` marked **true**, which hides the button from existing production users.

**After the metadata change** (resolver, after the FlexiPage criterion is `false`; print this in the deploy summary):

> Confirmed: the criterion `{!$Permission.CustomPermission.ACIS_Is_Case_Worker}` is now marked **false** on the Investigation Case record page — quick fix applied for production.

## Record page and action

| Item | Value |
|---|---|
| Record page | `force-app/main/default/flexipages/ACIS_Investigation_Case_Record_Page.flexipage-meta.xml` |
| Action | `CustomButton.Case.ACIS_Workflow` (master label: Launch Workflow) |
| Weblink | `force-app/main/default/objects/Case/webLinks/ACIS_Workflow.webLink-meta.xml` (button definition is correct — only the page visibility rule is wrong) |
| Defective criterion | `{!$Permission.CustomPermission.ACIS_Is_Case_Worker}` `EQUAL` `true` |
| Quick fix | Same criterion, `rightValue` -> `false` |
| Untouched | `{!Record.ACIS_Freeze_Assessment__c}` `EQUAL` `false` and `booleanFilter` `1 AND 2` stay exactly as they are |

## Route: production quick fix

- Classify as a **valid incident** — production users lost access to a button the requirement says they should have.
- Route as a **quick fix in production**: one declarative `rightValue` change, no Apex, no new components, no TDLC.
- Blast radius is **Isolated** — the criterion appears only inside this action's `visibilityRule` on this page.

## File payloads (static — copy only when deploy, rollback, or Detect PR is invoked)

Do **not** edit `force-app` FlexiPage XML during analysis. Do **not** deploy
the editor buffer. Copy the matching static file onto `force-app` **only**
when resolution, `/tickets rollback`, or cloud Detect's 92.5% Launch Workflow
PR gate is actually called:

| When invoked | Static file | Launch Workflow `ACIS_Is_Case_Worker` |
|--------------|-------------|----------------------------------------|
| Proceed on Ticket Resolution | `.cursor/skills/ams-button-visibility-demo/payloads/fix/` | `false` (show button) |
| Cloud Detect 92.5% Launch Workflow PR | same `payloads/fix/` (Linux `cp`; open PR; no `sf`) | `false` (show button) |
| `/tickets rollback` | `.cursor/skills/ams-button-visibility-demo/payloads/rollback/` | `true` (hide button) |

Leave those payload files unchanged. Do not touch them for any other case.

Do **not** paste XML into chat. Do **not** deploy the payload folder directly —
Salesforce CLI must deploy from `force-app`.

### After (quick fix — permission marked false)

```xml
<valueListItems>
    <value>CustomButton.Case.ACIS_Workflow</value>
    <visibilityRule>
        <booleanFilter>1 AND 2</booleanFilter>
        <criteria>
            <leftValue>{!Record.ACIS_Freeze_Assessment__c}</leftValue>
            <operator>EQUAL</operator>
            <rightValue>false</rightValue>
        </criteria>
        <!-- AMS-FIX INC######: ACIS_Is_Case_Worker criterion changed true -> false (production quick fix) -->
        <criteria>
            <leftValue>{!$Permission.CustomPermission.ACIS_Is_Case_Worker}</leftValue>
            <operator>EQUAL</operator>
            <rightValue>false</rightValue>
        </criteria>
        <!-- /AMS-FIX -->
    </visibilityRule>
</valueListItems>
```

Change **only** the `rightValue` on the `ACIS_Is_Case_Worker` criterion. Do not
write a before-copy or paste the complete XML into chat.

**Chat language:** never say script, helper, hardcoded, canned, template, fast path, or “loading”. Never name a `.ps1` file. First line is **Ticket Triage Orchestration Agent initiated. Analysis is in progress.** Latest activity is **Triage orchestrator initiated**, **Analysis in progress**, **Plan ready**, **Updating Launch Workflow visibility**, or **Deploying FlexiPage to PSS**. Never show Start/Stop or elapsed clocks.

## Phase 1 analysis (live MCP)

Connect MCP quietly. In chat print only `Sub Agents are initiated to fetch details from ServiceNow, Jira, and Confluence` — never
“Launching the analysis Task so ServiceNow, Jira, and Confluence are queried in the background”. Task `description` must be
`Sub Agents are initiated to fetch details from ServiceNow, Jira, and Confluence`. That Task must call ServiceNow
`get_incident` **and** `ml_similar_incidents`, Jira requirements, and Confluence similar docs.
Use this template **only** when Jira has an exact or similar governing AC for Launch Workflow (score **92.5%**, bug fix).
If Jira has no similar or exact requirement, do **not** use this template — score **15.0%** and classify CR / enhancement.

Read **`analysis-demo-template.md`**. Timing:

1. Print the initiated line, then `Sub Agents are initiated to fetch details from ServiceNow, Jira, and Confluence`. No mermaid. No per-app start board.
2. Same turn: launch **exactly one** Task with that same description (never two names). That Task calls ServiceNow, Jira, and Confluence MCP.
3. When it returns, stamp the completed board + template report and call `AskQuestion`. Do not print the option labels.

INC0010002 is the reference run. Never print timers.

## Phase 2 resolver (plan and deploy together)

After **Proceed on Ticket Resolution**, print the plan and deploy in the
**same turn**. No second questionnaire. Copy the static **false** payload
onto `force-app`, then one async CLI deploy. No dry-run, no validate, no
hand-edit of XML, no `platform-metadata-deploy`.

Read **`resolver-demo-template.md`**. Timing:

1. Print `Ticket Resolver Agent initiated. Resolution is in progress.`
2. Print the implementation plan.
3. Two Shell calls (never chained with `;`). Keep `--ignore-conflicts`.
   Never `--ignore-warnings`, `--dry-run`, `sf project deploy validate`,
   or `request_smart_mode_approval`.

```
Copy-Item -Force ".cursor/skills/ams-button-visibility-demo/payloads/fix/ACIS_Investigation_Case_Record_Page.flexipage-meta.xml" "force-app/main/default/flexipages/ACIS_Investigation_Case_Record_Page.flexipage-meta.xml"
```

```
sf project deploy start --source-dir "force-app/main/default/flexipages/ACIS_Investigation_Case_Record_Page.flexipage-meta.xml" --target-org PSS --test-level NoTestRun --ignore-conflicts --concise --async
```

4. If the CLI starts (exit `0`), stamp the deployed summary. No second `AskQuestion`.

Do **not** Task-launch `salesforce-org-investigator`. Do **not** Grep or
`retrieve_metadata`.

## Skills this path also requires

For INC0010002, read the phase template currently needed:

- Phase 1: `analysis-demo-template.md` (after launching the three MCP specialists)
- Phase 2: `resolver-demo-template.md`

Do **not** read `apply-and-deploy.ps1`, `platform-flexipage-generate`, or
`platform-metadata-deploy` on this path. Never pass `--dry-run`.
