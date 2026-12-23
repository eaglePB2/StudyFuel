---
issue_id: "SF-P4-CHKO-151"
name: "Scheduler service mirrors queue"
type: "Verification"
status: "Closed"

module: "CHKO"
github_issue: "None"
---
# The scheduler compose service matches queue and the override files are valid YAML.

**Test case:** docker-compose.yml:45-56 copies queue (build, restart, healthcheck disabled, volume, depends_on app healthy) with command schedule:work. 'docker compose config -q' passes for the base file, with compose.it.yml and with compose.rec.yml. schedule:list shows orders:expire every minute with withoutOverlapping.

**Result:** All three config checks silent (valid); schedule listed.

**Conclusion:** Correct; see SF-P4-CHKO-146 for the unused overrides.
