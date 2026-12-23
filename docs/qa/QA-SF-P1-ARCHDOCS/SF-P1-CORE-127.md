---
issue_id: "SF-P1-CORE-127"
name: "ERDs match the migrations"
type: "Verification"
status: "Closed"
module: "CORE"
github_issue: "None"
---
# The three ERDs match the 25 migrations: 22 tables, 15 drawn, 7 framework tables listed, key columns and constraints.

**Test case:** Read all 25 migrations and the models; counted `Schema::create` calls; compared every drawn table, column, type, FK, unique, CHECK and cardinality in 04a, 04b and 04c (04b rendered and read).

**Result:** 22 tables created: users, personal_access_tokens, email_codes, merchants, merchant_hours, foods, tags, food_tag (04a, 8); orders, order_items, payments, food_ratings (04b, 4); admin_audit_logs, faq_categories, faq_entries (04c, 3); plus password_reset_tokens, sessions, cache, cache_locks, jobs, job_batches, failed_jobs listed in the note. Column names, nullability, `slot_capacity` 1..50, weekday 1..7, stars 1..5, comment <= 500, quantity > 0, payments.driver paypal|fake|stripe, payments.order_id not unique (model hasOne), FK delete rules (admin_id and faq_category_id restrict), polymorphic audit subject with no FK, and the cardinalities (user 1 to 0..1 merchant, order 1 to N items and payments, item 1 to 0..1 rating) all match. No EmailCode model exists, as stated.

**Conclusion:** Pass.
