---
issue_id: "AF-P2-CORE-106"
name: Placeholder recolour wins the cascade
type: Verification
status: Closed
module: "CORE"
---
### The HEAD_END style overrides Filament's placeholder colour on every panel page.
> [!check]  Detailed Verification
> - **Test Case:** curl http://localhost:8102/admin/login and read the head; read the `@layer` blocks and placeholder rules in public/css/filament/filament/app.css; read the rendered `--gray-400` and `--gray-600` values.
> - **Result:** The `<style>` block is present after the stylesheet links. Filament's placeholder rules are in `@layer components`; unlayered CSS beats layered CSS, so the recolour applies regardless of selector specificity, light and dark. Values: gray-600 #525252, gray-400 #a1a1a1.
> - **Conclusion:** AF-P2-CORE-001 fixed. Computed from the CSS, not measured in a browser.
