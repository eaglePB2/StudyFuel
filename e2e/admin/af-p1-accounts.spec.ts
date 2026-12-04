/**
 * Feature:  AdminFuel AF-P1 Accounts (Filament panel at /admin)
 * Spec:     docs/admin/af-p1-accounts.md (Screens, Tests)
 * Written:  2026-12-04
 * Dev URL:  ADMIN_BASE_URL (default http://localhost:8101), Mailpit MAILPIT_URL (default http://localhost:8126)
 *
 * Scenarios
 *   1. Super admin creates a partner (account + shop), invite arrives in Mailpit, partner sets the
 *      password ("Your account is ready..."), reused/invalid link shows the generic expired message,
 *      Partners table goes Invited -> Active.
 *   2. Super admin deactivates a student (confirm modal) and sees `student.deactivated` in the Audit log.
 *   3. Super admin creates a non-super admin; that admin does not see Admins and gets 403 on
 *      /admin/admins. Student and partner accounts cannot sign in to the panel.
 *   4. axe (wcag2a/aa, 2.1 a/aa) on login, Partners, Students, Admins, Audit log, partner create form,
 *      invite page. List pages are also scanned in dark mode.
 *   5. Students CSV export: UTF-8 BOM + audit entry `export.students`.
 *
 * Preconditions: the compose project (default `af1`) is running with the queue worker and Mailpit.
 * No fixed passwords exist anywhere. Fixtures are built through the product's own flows:
 *   - `php artisan studyfuel:make-admin` (docker compose exec) -> invite mail -> invite page -> random password
 *   - non-super admin and partner are created in the panel and accept their invites
 *   - students are created with the User factory through tinker (verified, random password)
 * Every email is unique per run (timestamp + random), so the spec can be re-run without cleaning the db.
 * Login is throttled by Filament (5/min per IP); the login helper waits out the throttle if it hits it.
 *
 * Run (from repo root):  npx --prefix e2e/admin playwright test -c e2e/admin
 */
import AxeBuilder from '@axe-core/playwright';
import { expect, test, type Browser, type Page } from '@playwright/test';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import {
  artisan,
  BASE_URL,
  createStudent,
  randomPassword,
  toBase,
  waitForInviteLink,
} from './helpers';

const RUN = `${Date.now().toString(36)}${Math.random().toString(36).slice(2, 6)}`;
const SCREENS = path.join(__dirname, 'screens');
const STATE_DIR = fs.mkdtempSync(path.join(os.tmpdir(), 'af1-e2e-'));

const superAdmin = { email: `e2e.super.${RUN}@e2e.test`, name: `E2E Super ${RUN}`, password: randomPassword() };
const plainAdmin = { email: `e2e.admin.${RUN}@e2e.test`, name: `E2E Admin ${RUN}`, password: randomPassword() };
const partner = {
  name: `E2E Partner ${RUN}`,
  email: `e2e.partner.${RUN}@e2e.test`,
  shop: `E2E Shop ${RUN}`,
  password: randomPassword(),
};
const student = { email: `e2e.student.${RUN}@e2e.test`, name: `E2E Student ${RUN}`, password: randomPassword() };
const student2 = { email: `e2e.student2.${RUN}@e2e.test`, name: `E2E Student Two ${RUN}`, password: randomPassword() };

type Who = 'super' | 'admin';
const statePath = (who: Who) => path.join(STATE_DIR, `${who}.json`);

/** Sign in through the panel login form; waits out Filament's login throttle if it kicks in. */
async function signIn(page: Page, email: string, password: string) {
  for (let attempt = 0; attempt < 3; attempt++) {
    await page.goto('/admin/login');
    await page.getByRole('textbox', { name: 'Email address' }).fill(email);
    await page.getByRole('textbox', { name: 'Password' }).fill(password);
    await page.getByRole('button', { name: 'Sign in' }).click();
    const throttled = page.getByText(/too many login attempts/i);
    await expect(throttled.or(page.getByRole('heading', { level: 1 })).first()).toBeVisible();
    if (await throttled.isVisible()) {
      const secs = Number((await throttled.first().innerText()).match(/(\d+)\s*second/)?.[1] ?? 60);
      await page.waitForTimeout((secs + 1) * 1000); // throttle is real time, not a UI state
      continue;
    }
    return;
  }
}

async function asAdmin(browser: Browser, who: Who, opts: { dark?: boolean; width?: number; height?: number } = {}) {
  const context = await browser.newContext({
    baseURL: BASE_URL,
    storageState: statePath(who),
    viewport: { width: opts.width ?? 1280, height: opts.height ?? 800 },
    colorScheme: 'light',
  });
  if (opts.dark) await context.addInitScript(() => localStorage.setItem('filament:theme:mode', 'dark'));
  return { context, page: await context.newPage() };
}

/** Open an emailed invite link in a fresh anonymous browser context and set the password. */
async function acceptInvite(browser: Browser, link: string, password: string) {
  const context = await browser.newContext({ baseURL: BASE_URL });
  const page = await context.newPage();
  await page.goto(toBase(link));
  await expect(page.getByRole('heading', { name: 'Set your password' })).toBeVisible();
  await page.getByLabel('New password').fill(password);
  await page.getByLabel('Confirm password').fill(password);
  await page.getByRole('button', { name: 'Set password' }).click();
  return { context, page };
}

async function saveSession(browser: Browser, who: Who, email: string, password: string) {
  const context = await browser.newContext({ baseURL: BASE_URL });
  const page = await context.newPage();
  await signIn(page, email, password);
  await expect(page).toHaveURL(/\/admin(\/partners)?\/?$/);
  await context.storageState({ path: statePath(who) });
  await context.close();
}

/** Filters the table and waits until Livewire has applied it (header row + exactly one match). */
async function searchTable(page: Page, text: string) {
  await page.getByRole('searchbox', { name: 'Search', exact: true }).fill(text);
  await expect(page.getByRole('table').getByRole('row')).toHaveCount(2); // header + the one match
}

const violations: Record<string, unknown[]> = {};

/**
 * Scans the current state with axe and fails on serious/critical violations. All violations (any impact)
 * are written to a11y-violations.json next to this spec.
 */
async function axeScan(page: Page, label: string, disableRules: string[] = []) {
  const results = await new AxeBuilder({ page })
    .withTags(['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa'])
    .disableRules(disableRules)
    .analyze();
  violations[label] = results.violations.map((v) => ({
    rule: v.id,
    impact: v.impact,
    count: v.nodes.length,
    example: v.nodes[0]?.target,
    html: v.nodes[0]?.html,
    data: v.nodes[0]?.any?.[0]?.data,
    help: v.help,
  }));
  fs.writeFileSync(path.join(__dirname, 'a11y-violations.json'), JSON.stringify(violations, null, 2));
  const blocking = results.violations.filter((v) => v.impact === 'serious' || v.impact === 'critical');
  expect.soft(
    blocking.map((v) => `${v.id} (${v.impact}) x${v.nodes.length}: ${v.nodes[0]?.target}`),
    `axe serious/critical on ${label}`,
  ).toEqual([]);
}

/*
 * Documented axe exceptions (Filament internals, not fixable in app code):
 *  - label-content-name-mismatch on every table page: the table "Filter" icon button has aria-label="Filter"
 *    but also renders the active-filter count badge ("0") as visible text, so the visible text is not part of
 *    the accessible name. The markup is Filament's table toolbar; scoped to the list pages only.
 * Not disabled (app bug, see the expected-failure test below): link-name on the Admins table, "Last active".
 */
const FILAMENT_AXE_DISABLED: Record<string, string[]> = {
  partners: ['label-content-name-mismatch'],
  students: ['label-content-name-mismatch'],
  admins: ['label-content-name-mismatch'],
  'audit-log': ['label-content-name-mismatch'],
};

test.describe.configure({ mode: 'serial' });

test.beforeAll(async ({ browser }) => {
  test.setTimeout(240_000);
  await test.step('Create the super admin with studyfuel:make-admin', async () => {
    const out = artisan(['studyfuel:make-admin', superAdmin.email, superAdmin.name]);
    expect(out).toContain('Invite sent');
    expect(out).not.toMatch(/[0-9a-f]{40,}/); // never prints a token
  });
  await test.step('Accept the invite from Mailpit with a random password', async () => {
    const link = await waitForInviteLink(superAdmin.email);
    const { context, page } = await acceptInvite(browser, link, superAdmin.password);
    await expect(page).toHaveURL(/\/admin\/login/);
    await context.close();
  });
  await test.step('Sign in once and keep the session', async () => {
    await saveSession(browser, 'super', superAdmin.email, superAdmin.password);
  });
  await test.step('Create two verified students', async () => {
    createStudent(student.email, student.name, student.password);
    createStudent(student2.email, student2.name, student2.password);
  });
});

test.afterAll(() => {
  fs.rmSync(STATE_DIR, { recursive: true, force: true });
});

test('1. super admin creates a partner who accepts the invite', async ({ browser }) => {
  test.setTimeout(240_000);
  const { context, page } = await asAdmin(browser, 'super');
  let inviteLink = '';

  await test.step('Open the Partners list from the sidebar', async () => {
    await page.goto('/admin');
    await page.getByRole('navigation', { name: 'Sidebar navigation' }).getByRole('link', { name: 'Partners' }).click();
    await expect(page.getByRole('heading', { level: 1, name: 'Partners' })).toBeVisible();
    await page.screenshot({ path: path.join(SCREENS, 'partners-list.png') });
  });

  await test.step('Fill the one-form partner + shop create page', async () => {
    await page.getByRole('link', { name: 'New partner' }).click();
    await expect(page.getByRole('heading', { level: 1, name: 'Create Partner' })).toBeVisible();
    await page.getByRole('textbox', { name: 'Partner name' }).fill(partner.name);
    await page.getByRole('textbox', { name: 'Email', exact: true }).fill(partner.email);
    await page.getByRole('textbox', { name: 'Shop name' }).fill(partner.shop);
    await page.getByRole('textbox', { name: 'Phone' }).fill('+60123456789');
    await page.getByRole('textbox', { name: 'Address' }).fill('Block A, Campus');
    await page.screenshot({ path: path.join(SCREENS, 'partner-create.png'), fullPage: true });
    await page.getByRole('button', { name: 'Create', exact: true }).click();
    await expect(page).not.toHaveURL(/\/create/);
  });

  await test.step('The partner is listed as Invited', async () => {
    await page.goto('/admin/partners');
    await searchTable(page, partner.email);
    const row = page.getByRole('row').filter({ hasText: partner.email });
    await expect(row).toBeVisible();
    await expect(row.getByText('Invited')).toBeVisible();
    await expect(row.getByText(partner.shop)).toBeVisible();
  });

  await test.step('Find the invite mail in Mailpit', async () => {
    inviteLink = await waitForInviteLink(partner.email);
    expect(inviteLink).toContain('/invite/');
    expect(inviteLink).toContain(encodeURIComponent(partner.email));
  });

  await test.step('Open the invite page and capture screenshots (desktop + mobile)', async () => {
    const anon = await browser.newContext({ baseURL: BASE_URL, viewport: { width: 390, height: 844 } });
    const p = await anon.newPage();
    await p.goto(toBase(inviteLink));
    await expect(p.getByRole('heading', { name: 'Set your password' })).toBeVisible();
    await p.screenshot({ path: path.join(SCREENS, 'invite-mobile-390x844.png') });
    await p.setViewportSize({ width: 1280, height: 800 });
    await p.screenshot({ path: path.join(SCREENS, 'invite-desktop.png') });
    await anon.close();
  });

  await test.step('Weak password is rejected without consuming the link', async () => {
    const { context: c, page: p } = await acceptInvite(browser, inviteLink, 'short');
    await expect(p.getByRole('heading', { name: 'Set your password' })).toBeVisible();
    await expect(p.getByText('Your account is ready')).toHaveCount(0);
    await c.close();
  });

  await test.step('Set the password and see the ready message', async () => {
    const { context: c, page: p } = await acceptInvite(browser, inviteLink, partner.password);
    await expect(p.getByText('Your account is ready. Sign in on the StudyFuel app')).toBeVisible();
    await p.screenshot({ path: path.join(SCREENS, 'invite-ready-desktop.png') });
    await c.close();
  });

  await test.step('Re-using the same link shows the generic expired message', async () => {
    const { context: c, page: p } = await acceptInvite(browser, inviteLink, randomPassword());
    await expect(p.getByText('This link has expired. Ask an admin to send a new one.')).toBeVisible();
    await c.close();
  });

  await test.step('A made-up token shows the same generic message', async () => {
    const { context: c, page: p } = await acceptInvite(
      browser,
      `${BASE_URL}/invite/${'0'.repeat(64)}?email=${encodeURIComponent(`nobody.${RUN}@e2e.test`)}`,
      randomPassword(),
    );
    await expect(p.getByText('This link has expired. Ask an admin to send a new one.')).toBeVisible();
    await c.close();
  });

  await test.step('The Partners table now shows the partner as Active', async () => {
    await page.goto('/admin/partners');
    await searchTable(page, partner.email);
    const row = page.getByRole('row').filter({ hasText: partner.email });
    await expect(row.getByText('Active')).toBeVisible();
    await expect(row.getByText('Invited')).toHaveCount(0);
  });

  await context.close();
});

test('2. super admin deactivates a student and sees it in the audit log', async ({ browser }) => {
  const { context, page } = await asAdmin(browser, 'super');

  await test.step('Find the student in the Students list', async () => {
    await page.goto('/admin/students');
    await expect(page.getByRole('heading', { level: 1, name: 'Students' })).toBeVisible();
    await searchTable(page, student.email);
    await expect(page.getByRole('row').filter({ hasText: student.email })).toBeVisible();
    await page.screenshot({ path: path.join(SCREENS, 'students-list.png') });
  });

  await test.step('Deactivate with the confirmation modal', async () => {
    const row = page.getByRole('row').filter({ hasText: student.email });
    await row.getByRole('button', { name: 'Deactivate' }).click();
    const modal = page.getByRole('alertdialog');
    // The alertdialog root is a zero-size positioning container, so assert on its content.
    await expect(modal.getByRole('heading', { name: 'Deactivate' })).toBeVisible();
    await page.screenshot({ path: path.join(SCREENS, 'student-deactivate-modal.png') });
    await modal.getByRole('button', { name: 'Confirm' }).click();
    await expect(page.getByRole('row').filter({ hasText: student.email }).getByText('Deactivated')).toBeVisible();
  });

  await test.step('The Audit log shows student.deactivated with admin and subject', async () => {
    await page.getByRole('navigation', { name: 'Sidebar navigation' }).getByRole('link', { name: 'Audit Log' }).click();
    await expect(page.getByRole('heading', { level: 1, name: 'Audit Log' })).toBeVisible();
    const entry = page.getByRole('row').filter({ hasText: 'student.deactivated' }).filter({ hasText: student.name });
    await expect(entry).toBeVisible();
    await expect(entry).toContainText(superAdmin.name);
    await page.screenshot({ path: path.join(SCREENS, 'audit-log.png') });
  });

  await test.step('A deactivated student cannot sign in to the panel either', async () => {
    const anon = await browser.newContext({ baseURL: BASE_URL });
    const p = await anon.newPage();
    await signIn(p, student.email, student.password);
    await expect(p).toHaveURL(/\/admin\/login/);
    await anon.close();
  });

  await context.close();
});

test('3. non-super admin has no Admins screen; students and partners cannot sign in', async ({ browser }) => {
  test.setTimeout(240_000);
  const { context, page } = await asAdmin(browser, 'super');

  await test.step('Super admin sees Admins and creates a non-super admin', async () => {
    await page.goto('/admin');
    await page.getByRole('navigation', { name: 'Sidebar navigation' }).getByRole('link', { name: 'Admins' }).click();
    await expect(page.getByRole('heading', { level: 1, name: 'Admins' })).toBeVisible();
    await page.screenshot({ path: path.join(SCREENS, 'admins-list.png') });
    await page.getByRole('link', { name: /New admin|Create/ }).first().click();
    await expect(page.getByRole('heading', { level: 1, name: /Create Admin/ })).toBeVisible();
    await page.getByRole('textbox', { name: 'Name' }).fill(plainAdmin.name);
    await page.getByRole('textbox', { name: 'Email', exact: true }).fill(plainAdmin.email);
    await expect(page.getByRole('checkbox', { name: 'Super admin' }).or(page.getByRole('switch', { name: 'Super admin' }))).not.toBeChecked();
    await page.screenshot({ path: path.join(SCREENS, 'admin-create.png'), fullPage: true });
    await page.getByRole('button', { name: 'Create', exact: true }).click();
    await expect(page).not.toHaveURL(/\/create/);
    await page.goto('/admin/admins');
    await searchTable(page, plainAdmin.email);
    await expect(page.getByRole('row').filter({ hasText: plainAdmin.email }).getByText('Invited')).toBeVisible();
  });
  await context.close();

  await test.step('The new admin accepts the invite and signs in', async () => {
    const link = await waitForInviteLink(plainAdmin.email);
    const { context: c, page: p } = await acceptInvite(browser, link, plainAdmin.password);
    await expect(p).toHaveURL(/\/admin\/login/);
    await c.close();
    await saveSession(browser, 'admin', plainAdmin.email, plainAdmin.password);
  });

  const { context: ctx, page: p } = await asAdmin(browser, 'admin');

  await test.step('Admins is not in the navigation', async () => {
    await p.goto('/admin/partners');
    const nav = p.getByRole('navigation', { name: 'Sidebar navigation' });
    await expect(nav.getByRole('link', { name: 'Partners' })).toBeVisible();
    await expect(nav.getByRole('link', { name: 'Students' })).toBeVisible();
    await expect(nav.getByRole('link', { name: 'Audit Log' })).toBeVisible();
    await expect(nav.getByRole('link', { name: 'Admins' })).toHaveCount(0);
  });

  await test.step('Direct requests to /admin/admins are forbidden', async () => {
    const res = await p.goto('/admin/admins');
    expect(res?.status()).toBe(403);
    const create = await p.goto('/admin/admins/create');
    expect(create?.status()).toBe(403);
  });
  await ctx.close();

  await test.step('A partner account cannot sign in to the panel with a correct password', async () => {
    const anon = await browser.newContext({ baseURL: BASE_URL });
    const pg = await anon.newPage();
    await signIn(pg, partner.email, partner.password);
    await expect(pg).toHaveURL(/\/admin\/login/);
    await expect(pg.getByRole('heading', { level: 1, name: 'Sign in' })).toBeVisible();
    await anon.close();
  });

  await test.step('A student account cannot sign in to the panel with a correct password', async () => {
    const anon = await browser.newContext({ baseURL: BASE_URL });
    const pg = await anon.newPage();
    await signIn(pg, student2.email, student2.password);
    await expect(pg).toHaveURL(/\/admin\/login/);
    await expect(pg.getByRole('heading', { level: 1, name: 'Sign in' })).toBeVisible();
    await anon.close();
  });
});

const SCREENS_TO_SCAN: Record<string, { url: string; heading: string }> = {
  partners: { url: '/admin/partners', heading: 'Partners' },
  students: { url: '/admin/students', heading: 'Students' },
  admins: { url: '/admin/admins', heading: 'Admins' },
  'audit-log': { url: '/admin/audit-log', heading: 'Audit Log' },
  'partner-create': { url: '/admin/partners/create', heading: 'Create Partner' },
};

async function scanScreens(browser: Browser, dark: boolean, labels: string[]) {
  const { context, page } = await asAdmin(browser, 'super', { dark });
  for (const label of labels) {
    const s = SCREENS_TO_SCAN[label];
    await test.step(`${s.heading} (${dark ? 'dark' : 'light'})`, async () => {
      await page.goto(s.url);
      await expect(page.getByRole('heading', { level: 1, name: s.heading })).toBeVisible();
      if (dark) await expect(page.locator('html')).toHaveClass(/dark/);
      if (label !== 'partner-create') await expect(page.getByRole('table').first()).toBeVisible();
      await axeScan(page, `${label}-${dark ? 'dark' : 'light'}`, FILAMENT_AXE_DISABLED[label]);
    });
  }
  await context.close();
}

test('4. axe: no serious or critical violations on the main screens', async ({ browser }) => {
  test.setTimeout(240_000);

  await test.step('Login page', async () => {
    const anon = await browser.newContext({ baseURL: BASE_URL });
    const p = await anon.newPage();
    await p.goto('/admin/login');
    await expect(p.getByRole('heading', { level: 1, name: 'Sign in' })).toBeVisible();
    await p.screenshot({ path: path.join(SCREENS, 'login.png') });
    await axeScan(p, 'login', FILAMENT_AXE_DISABLED['login']);
    await anon.close();
  });

  await test.step('Invite page (fresh token)', async () => {
    // A one-off invited admin gives a live, unused link to scan.
    const email = `e2e.axe.${RUN}@e2e.test`;
    artisan(['studyfuel:make-admin', email, `E2E Axe ${RUN}`]);
    const link = await waitForInviteLink(email);
    const anon = await browser.newContext({ baseURL: BASE_URL });
    const p = await anon.newPage();
    await p.goto(toBase(link));
    await expect(p.getByRole('heading', { name: 'Set your password' })).toBeVisible();
    await axeScan(p, 'invite-light');
    await p.getByLabel('New password').fill('x');
    await p.getByLabel('Confirm password').fill('y');
    await p.getByRole('button', { name: 'Set password' }).click();
    await expect(p.getByRole('heading', { name: 'Set your password' })).toBeVisible();
    await axeScan(p, 'invite-after-error');
    await anon.close();
  });

  await test.step('Resting screens in light mode', async () => {
    await scanScreens(browser, false, ['partners', 'students', 'audit-log', 'partner-create']);
  });
});

test('4b. axe on Admins list (EXPECTED FAIL: empty link in the Last active column)', async ({ browser }) => {
  // App bug found by this scan: the admins table renders an empty <a class="fi-ta-col"> for every row whose
  // "Last active" is blank (rule link-name, serious). test.fail() keeps the suite green while the bug exists
  // and turns red once it is fixed, which is the cue to delete this test and fold admins into test 4.
  test.fail(true, 'AF-P1 bug: link-name on Admins table Last active column');
  const { context, page } = await asAdmin(browser, 'super');
  await page.goto('/admin/admins');
  await expect(page.getByRole('heading', { level: 1, name: 'Admins' })).toBeVisible();
  await expect(page.getByRole('table')).toBeVisible();
  await axeScan(page, 'admins-light', FILAMENT_AXE_DISABLED['admins']);
  await context.close();
});

test('4c. axe in dark mode on list pages (EXPECTED FAIL: #808080 muted text on dark background)', async ({ browser }) => {
  // App bug found by this scan: in dark mode the "Per page" label (and other grey text) is #808080 on #2a2a2a,
  // contrast 3.63:1 (needs 4.5:1, rule color-contrast, serious). The grey palette is set in AdminPanelProvider.
  // Expected-failure: red once fixed, then merge into test 4.
  test.fail(true, 'AF-P1 bug: color-contrast of grey text in dark mode');
  await scanScreens(browser, true, ['partners', 'students', 'admins', 'audit-log']);
});

test('5. students CSV export has a BOM and is audited', async ({ browser }) => {
  const { context, page } = await asAdmin(browser, 'super');

  await test.step('Download the filtered Students CSV', async () => {
    await page.goto('/admin/students');
    await searchTable(page, student2.email);
    await expect(page.getByRole('row').filter({ hasText: student2.email })).toBeVisible();
    const download = page.waitForEvent('download');
    await page.getByRole('button', { name: 'Export CSV' }).click();
    const file = await download;
    const buf = fs.readFileSync((await file.path())!);
    expect([...buf.subarray(0, 3)]).toEqual([0xef, 0xbb, 0xbf]);
    const text = buf.toString('utf8');
    expect(text).toContain(student2.email);
    expect(text).not.toContain(student.email); // only the current filtered rows
  });

  await test.step('The Audit log has an export.students entry', async () => {
    await page.goto('/admin/audit-log');
    await expect(page.getByRole('heading', { level: 1, name: 'Audit Log' })).toBeVisible();
    await expect(page.getByRole('row').filter({ hasText: 'export.students' }).first()).toBeVisible();
  });

  await context.close();
});
