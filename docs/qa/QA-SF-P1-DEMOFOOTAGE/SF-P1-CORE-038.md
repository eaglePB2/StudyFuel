---
issue_id: "SF-P1-CORE-038"
name: Generated pictures written to shared storage
type: Wishlist
status: Open
severity: Low
module: "CORE"
---
### The seeder (and its Feature test) write about 42 JPEGs into the real local disk with no cleanup.
> [!warning]  Detailed UX / Refactoring Anatomy
> - **Issue Classification:** Test hygiene / side effect
> - **Observation:** `DemoFootageSeeder.php:179` writes via `Storage::disk('local')`, i.e. `backend/storage/app/private/{foods,merchants}`, which compose bind-mounts from the host (`docker-compose.yml:11`), so the rec1 stack and the normal dev stack share the folder. `DemoFootageTest.php:172-181` seeds without `Storage::fake`, so every test run touches the same real folder. Names are deterministic (md5 of the name), so files are overwritten, not multiplied, and the folder is gitignored (`storage/app/.gitignore`).
> - **Root Cause:** No fake disk in the test; no clean-up step in the runner.
> - **Impact:** Low: about 42 small orphan files in a gitignored folder; nothing breaks.
> - **Action Items:**
>   - [ ] `Backend`: In `DemoFootageTest`, call `Storage::fake('local')` before seeding. Optionally note the folder in the docs as clean-up after recording.
>   - [ ] `Frontend`: None
