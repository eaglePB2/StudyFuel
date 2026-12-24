---
issue_id: "SF-P2-AUTH-117"
name: "Domain matching bypass cases rejected"
type: "Verification"
status: "Closed"
module: "AUTH"
github_issue: "None"
---
# Subdomain matching cannot be bypassed with the listed tricks.

**Test case:** Read RegisterRequest.php:40-52, Email.php, config/studyfuel.php:11-14 and RegisterTest.php; reasoned each case.

**Result:** Uppercase and surrounding spaces are normalised first. Trailing dot (utm.my.), unicode or IDN look-alikes, and leading-dot or wildcard entries do not match and fail closed (strtolower is byte-based). evilutm.my, utm.my.evil.com and graduate.utm.com fail, as tested. Several @ signs: strrchr takes the last one, and the email rule rejects an unquoted extra @; a quoted local part ends at the real domain, so mail goes to the allowed domain. The empty entry is dropped by the config loader. Email verification still proves inbox control. Existing subdomain registrants can now be staff or alumni (accepted in ADR 0002). Tests not run by QA.

**Conclusion:** No bypass found; hardening in SF-P2-AUTH-115, 116.
