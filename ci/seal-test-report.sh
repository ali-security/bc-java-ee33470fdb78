#!/bin/sh
# Prints the JUnit XML totals of every test task that ran, then each skipped test with its
# reason, so the test result is the last output of the Travis job.
python3 - <<'EOF'
import glob, xml.etree.ElementTree as ET
tot = {"tests": 0, "failures": 0, "errors": 0, "skipped": 0}
skips = []
for f in sorted(glob.glob("*/build/test-results/**/*.xml", recursive=True)):
    r = ET.parse(f).getroot()
    for k in tot:
        tot[k] += int(r.get(k, 0))
    for tc in r.iter("testcase"):
        s = tc.find("skipped")
        if s is not None:
            skips.append("%s.%s: %s" % (tc.get("classname"), tc.get("name"), s.get("message") or "skipped without message"))
print("SEAL JUNIT TOTAL: %d tests, %d passed, %d failures, %d errors, %d skipped" % (
    tot["tests"], tot["tests"] - tot["failures"] - tot["errors"] - tot["skipped"],
    tot["failures"], tot["errors"], tot["skipped"]))
for s in skips:
    print("SEAL SKIPPED " + s)
EOF
