---
issue_id: "AF-P4-DASH-105"
name: Access, URL window and panel home
type: Verification
status: Closed
module: "DASH"
---
### Every admin (including super admin) opens /admin; students and partners get 403; guests go to login; ?window= is kept.
> [!check]  Detailed Verification
> - **Test Case:** DashboardTest access dataset, guest redirect, Livewire window property with bogus and 90d values.
> - **Result:** Pass. Dashboard is registered with ->pages() as the home; no AccountWidget is in the diff; Filament's panel check is the server-side gate.
> - **Conclusion:** Admin-only access holds.
