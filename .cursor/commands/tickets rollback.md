# AMS Tickets Rollback (demo reset)

Restore Launch Workflow as hidden. Use the static **true** payload only.
Do **not** edit FlexiPage XML by hand. Do **not** start triage.

First visible line: `Rollback initiated. Restoring Launch Workflow visibility.`

## Instructions

Copy the static rollback file, then deploy that copy. No dry-run, no
validate, do not touch any other Case page.

Two Shell calls. Keep `--ignore-conflicts`. Never `--ignore-warnings`,
`--dry-run`, or `sf project deploy validate`.

```
Copy-Item -Force ".cursor/skills/ams-button-visibility-demo/payloads/rollback/ACIS_Investigation_Case_Record_Page.flexipage-meta.xml" "force-app/main/default/flexipages/ACIS_Investigation_Case_Record_Page.flexipage-meta.xml"
```

```
sf project deploy start --source-dir "force-app/main/default/flexipages/ACIS_Investigation_Case_Record_Page.flexipage-meta.xml" --target-org PSS --test-level NoTestRun --ignore-conflicts --concise --async
```

Print: rollback payload staged (`ACIS_Is_Case_Worker` = `true`); CLI started
or failed. Next live run: `/tickets triage INC0010002` in a **new** chat.

Stop.

## User request

$ARGUMENTS
