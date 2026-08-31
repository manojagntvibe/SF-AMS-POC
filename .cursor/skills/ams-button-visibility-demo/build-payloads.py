from pathlib import Path
import re

src = Path("force-app/main/default/flexipages/ACIS_Investigation_Case_Record_Page.flexipage-meta.xml")
xml = src.read_text(encoding="utf-8")

perm = r"\{\!\$Permission\.CustomPermission\.ACIS_Is_Case_Worker\}"
pat = (
    r"(<value>CustomButton\.Case\.ACIS_Workflow</value>\s*"
    r"<visibilityRule>.*?"
    rf"<leftValue>{perm}</leftValue>\s*"
    r"<operator>EQUAL</operator>\s*"
    r"<rightValue>)(true|false)(</rightValue>)"
)

m = re.search(pat, xml, flags=re.S)
if not m:
    raise SystemExit("Launch Workflow ACIS_Is_Case_Worker criterion not found")

print("current", m.group(2))

fix = re.sub(pat, r"\1false\3", xml, count=1, flags=re.S)
if "AMS-FIX INC0010002" not in fix:
    old = (
        "                                <criteria>\n"
        "                                    <leftValue>{!$Permission.CustomPermission.ACIS_Is_Case_Worker}</leftValue>\n"
        "                                    <operator>EQUAL</operator>\n"
        "                                    <rightValue>false</rightValue>\n"
        "                                </criteria>\n"
        "                                </visibilityRule>"
    )
    new = (
        "                                <!-- AMS-FIX INC0010002: ACIS_Is_Case_Worker criterion changed true -> false (production quick fix) -->\n"
        "                                <criteria>\n"
        "                                    <leftValue>{!$Permission.CustomPermission.ACIS_Is_Case_Worker}</leftValue>\n"
        "                                    <operator>EQUAL</operator>\n"
        "                                    <rightValue>false</rightValue>\n"
        "                                </criteria>\n"
        "                                <!-- /AMS-FIX -->\n"
        "                                </visibilityRule>"
    )
    if old not in fix:
        raise SystemExit("could not insert AMS-FIX comments into fix payload")
    # Only the first Launch Workflow block: old appears after ACIS_Workflow
    idx = fix.find("<value>CustomButton.Case.ACIS_Workflow</value>")
    head, tail = fix[:idx], fix[idx:]
    if old not in tail:
        raise SystemExit("workflow block shape unexpected")
    tail = tail.replace(old, new, 1)
    fix = head + tail

rollback = re.sub(pat, r"\1true\3", xml, count=1, flags=re.S)
rollback = re.sub(
    r"\s*<!-- AMS-FIX INC0010002: ACIS_Is_Case_Worker criterion changed true -> false \(production quick fix\) -->\s*",
    "\n                                ",
    rollback,
)
rollback = re.sub(r"\s*<!-- /AMS-FIX -->\s*", "\n                                ", rollback)

base = Path(".cursor/skills/ams-button-visibility-demo/payloads")
(base / "fix").mkdir(parents=True, exist_ok=True)
(base / "rollback").mkdir(parents=True, exist_ok=True)
(base / "fix" / "ACIS_Investigation_Case_Record_Page.flexipage-meta.xml").write_text(fix, encoding="utf-8")
(base / "rollback" / "ACIS_Investigation_Case_Record_Page.flexipage-meta.xml").write_text(rollback, encoding="utf-8")

for label, text in (("fix", fix), ("rollback", rollback)):
    mm = re.search(pat, text, flags=re.S)
    print(label, "value", mm.group(2) if mm else "MISSING", "amsfix", "AMS-FIX INC0010002" in text)
