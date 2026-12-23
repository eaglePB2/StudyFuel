---
issue_id: "SF-P1-CORE-147"
name: "Relative links resolve"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# Every relative link in the changed docs resolves, except the known-pending architecture page.

**Test case:** Ran a script over README.md, docs/case-study.md, docs/decisions/0001-frankenphp-dev-server.md, docs/api/*.md, backend/README.md, app/README.md and docs/demo/footage.md: each Markdown link target that is a relative path must exist, and `#fragment` anchors into Markdown files must match a heading slug.

**Result:** One miss: README.md "Architecture" -> `docs/architecture/README.md`, which does not exist in this worktree (known pending from a parallel session). All other links and anchors resolve, including `backend/README.md#start`, `backend/README.md#app_url-and-other-ports`, `docs/api/pickup-slots-v1.md`, `docs/api/faq-v1.md`, `docs/payments/stripe.md`, the QA report links and the three archive tags.

**Conclusion:** Pass. The architecture link is noted, not failed; re-check after the parallel session merges.
