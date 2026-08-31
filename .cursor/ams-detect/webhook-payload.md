# AMS Detect — ServiceNow webhook payload

Cloud Detect is **incident insert → REST POST → Cursor Automation webhook**.
Do not put the webhook URL or API key in this repo.

Cursor: save the automation so it has a webhook URL and key
([webhook triggers](https://cursor.com/docs/cloud-agent/automations)).
ServiceNow: store them in the credential you already configured.

## HTTP

- Method: `POST`
- Header: `Authorization: Bearer <Cursor webhook API key>`
- Header: `Content-Type: application/json`
- One incident per request

## Fields

| Field | Required | Notes |
|---|---|---|
| `number` | yes | e.g. `INC0010002` |
| `sys_id` | yes | For `add_comment` and `ml_similar_incidents` |
| `short_description` | no | Used to classify |
| `description` | no | Used to classify |
| `category` | no | |
| `subcategory` | no | |
| `state` | no | |
| `assignment_group` | no | Should be Salesforce support Team when the BR fires |
| `sys_created_on` | no | |

If `number` or `sys_id` is missing, the Cloud Agent prints `STATUS=BLOCKED`.

## Sample body

```json
{
  "number": "INC0010002",
  "sys_id": "00000000000000000000000000000001",
  "short_description": "Launch Workflow button not visible on Investigation Case",
  "description": "Existing production users cannot see Launch Workflow on the Investigation Case record page.",
  "category": "software",
  "subcategory": "salesforce",
  "state": "1",
  "assignment_group": "Salesforce support Team",
  "sys_created_on": "2026-08-31 02:00:00"
}
```

Use a real `sys_id` from the instance.

## ServiceNow trigger (already in place)

**Business Rule** (or Flow) on **Incident Created** when assignment group is
**Salesforce support Team**. Insert only — do not fire on update.

The BR POSTs the fields above to the Cursor webhook. Retry 5xx. Keep the
Bearer key in the Connection & Credential alias, not in the BR script if
you can avoid it.

Outbound HTTPS to Cursor must be allowed on `dev366273`.

## After the POST

Run History is a **webhook** run. The agent calls `ml_similar_incidents`,
Jira, Confluence, then `add_comment` with the short report. Same INC again
must not get a second **analysis** comment (Memories `comment_posted`). A
92.5% Launch Workflow match may add a separate PR comment (`pr_posted`).
