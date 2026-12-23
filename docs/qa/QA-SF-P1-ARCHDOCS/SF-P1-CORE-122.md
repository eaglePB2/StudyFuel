---
issue_id: "SF-P1-CORE-122"
name: "README says admins can delete nothing"
type: "Bug"
status: "Closed"
severity: "Medium"
module: "CORE"
github_issue: "None"
---
# The 05c use-case note says "Admins have no delete anywhere (policies return false)", but admins can delete FAQ rows and tags.

## Summary

### Description

The "Left out" note under the admin use-case diagram claims no admin can delete anything because policies return false. `FaqPolicy::delete` returns `true`, the FAQ admin actions include a delete, and the tag tools can delete a tag. The same diagram even draws "Rename, merge or delete tags", so the README contradicts its own picture.

### Expected behavior

* The note says what is true: accounts, shops, foods, reviews and orders cannot be deleted by an admin, while FAQ entries and tags can.

### Actual behavior

* `backend/app/Policies/FaqPolicy.php` `delete()` returns `true` (comment: "every admin can create, edit, reorder and delete it").
* `backend/app/Filament/Support/FaqActions.php:30` uses Filament's `DeleteAction`; `Services/Admin/Audit` records `faq.deleted` and `tag.deleted`.
* `CataloguePolicy::manage` is documented to cover "tag rename, merge and delete".

### Potential Impact

* A reader (or the examiner) believes the audit trail never needs a "deleted" case, or that the admin role is more restricted than it is.

### Suggested Action Items

- [ ] `Docs`: reword the 05c "Left out" sentence to "Admins cannot delete accounts, shops, foods, reviews or orders (policies return false); FAQ entries and tags are the only things they can delete."

### Screenshots

None. Not a visual finding.

## Detail

**Issue classification:** Bug, Medium. A wrong statement of fact in documentation that is meant to be fact-checked against code.

**Root cause:** The note generalised from the account and catalogue policies and missed the FAQ policy and tag actions.

**Evidence:**

- Read `FaqPolicy.php` (all methods), `PartnerPolicy.php`, `StudentPolicy.php`, `CataloguePolicy.php`, `AdminAuditLogPolicy.php`, `AdminPolicy.php`: only Faq `delete` is `true`; `grep DeleteAction backend/app/Filament` finds `FaqActions.php:30`; audit actions `faq.deleted`, `tag.deleted` appear in `app/Services/Admin`.

**Not checked:** Whether the Filament UI exposes the FAQ delete button on both FAQ resources (policy and action exist).

## History

**Re-audit 2026-12-23 (HEAD f08101f plus uncommitted working-tree changes):** Closed. docs/architecture/README.md (05c note) now reads that admins cannot delete accounts, shops, foods, ratings, orders or audit entries (policies return false; foods and ratings are hidden), and that FAQ entries (FaqPolicy::delete, FaqActions.php:30) and tags (TagResource.php:67, Tags.php) are the only things they can delete. Verified against all six policies (Admin, Partner, Student, Catalogue, AdminAuditLog delete/deleteAny return false; FaqPolicy::delete true, deleteAny false) and `grep DeleteAction|->delete(` in app/Filament (only FaqActions.php:30 and TagResource.php:71). Residual: the sentence says both are shown in the diagram, but the FAQ delete is only implied by 'Edit the FAQ' (see SF-P1-CORE-133).

**Closed 2026-12-23:** fixed by the code-worker on the working tree (docs only). Pull request: none yet (uncommitted). Checked by: reading the policies and Filament actions. Not tested: None
