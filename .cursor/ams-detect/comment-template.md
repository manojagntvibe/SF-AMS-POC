# Additional Comments template (mandatory)

Post this shape via ServiceNow MCP `add_comment` (`table: incident`).
It is a proposal for the caller to review. It is not a resolution.
Use the same text in Cursor Run History.

```text
Proposed analysis — pending review (not applied)

# Ticket Analysis: <number>

## 1. Triage Summary

| Classification | Confidence | Resolution Route | Current Status |
|----------------|------------|------------------|----------------|
| Valid incident OR Invalid · Enhancement | 92.5% OR 15.0% | Quick fix OR CR / enhancement | Awaiting approval |

**Issue**

<one sentence: what the user cannot do>

## 2. Root Cause and Recommended Fix

| Component | Current Finding | Required Action |
|-----------|-----------------|-----------------|
| <component> | <API name or current value> | <update / no change / keep unchanged> |

**Root cause:** <one sentence citing Jira KEY and/or Confluence title and/or similar INC>

**Proposed change:** <one sentence from those sources only>

## 3. Supporting Evidence

| Source | Key Finding | Match |
|--------|-------------|-------|
| Incident analysis | <one sentence> | Confirmed |
| <Jira KEY or none> requirement | <what the AC says, or no similar or exact AC> | 92.5% or 15.0% or unavailable |
| Process mapping | <Confluence title, or unavailable> | <score% or unavailable> |
| Similar incidents | <INC list or No similar tickets found> | <score% or none> |

## Next Step

If this run opens a PR, review the PR. Detect does not deploy. To deploy to PSS, run /tickets triage <number> and Proceed on Ticket Resolution.

No product files have been deployed.
```

## PR posted (second comment only)

Use this **only** after a 92.5% Launch Workflow FlexiPage PR opens. Do not paste the full analysis report again. One PR comment per INC (`pr_posted`).

```text
Proposed change submitted (not merged)

Confidence: 92.5%
Classification: Valid incident
PR: <PR number and URL>

Detect did not deploy. Merge is a human step. To deploy to PSS, run /tickets triage <number> and Proceed on Ticket Resolution.
```

## How to fill (evidence only)

Issue, root cause, proposed change, and component rows come **only** from the webhook plus live Jira stories/ACs, Confluence pages, and similar ServiceNow incidents. Do not use a canned FlexiPage or Launch Workflow recipe. Name a Jira KEY only if that issue was fetched and governs this INC. If no source names a component, one row: To be confirmed / not named in Jira/Confluence/similar SN / review after `/tickets triage`.

## Forbidden in the comment

- Resolved, Closed, deployed, applied, fixed
- `update_incident` state changes
- Work notes (`add_work_note`)
- A second **analysis** comment when `comment_posted` is already true (the PR comment above is the only allowed extra comment)
- `AskQuestion` option labels
