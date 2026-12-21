---
issue_id: "SF-P1-CORE-079"
name: DemoFootage move and registration confirmed
type: Verification
status: Closed
module: "CORE"
---
### The command lives in `Console/Dev`, is registered only in local/testing, and nothing references the old namespace.
> [!check]  Detailed Verification
> - **Test Case:** Searched the repo (excluding vendor, node_modules, .git) for `Commands\DemoFootage`; read `AppServiceProvider.php:96-98, 102-105` and `DemoFootage.php:49-74`.
> - **Result:** No remaining reference to `App\Console\Commands\DemoFootage` (the namespace line, `use` in the provider and test all point to `Dev`). Registration sits in the same `devCommandsEnabled` block as the other dev commands. `wipeIsSafe()` is true with no users table or only `@footage.example` users; code reads correct (but see 076 for the test gap).
> - **Conclusion:** CORE-031 move and CORE-030 guard code are correct.
