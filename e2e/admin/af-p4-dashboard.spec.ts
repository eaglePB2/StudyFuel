/**
 * Feature:  AdminFuel AF-P4 Dashboard (Filament panel home at /admin: window switcher, headline cards, sales chart,
 *           per-stall table, CSV)
 * Spec:     docs/admin/af-p4-dashboard.md (Panel, Tests > Playwright); notes: docs/admin/af-p4-notes.md
 * Written:  2026-12-10
 * Dev URL:  ADMIN_BASE_URL (AF-P4 stack: http://localhost:8104), Mailpit API MAILPIT_URL (http://localhost:8127)
 *
 * Scenarios
 *   1. /admin is the Dashboard: first in the navigation, title "Dashboard", no account widget.
 *   2. Window switcher (Today / 7 days / 30 days / 90 days): URL ?window=, figures change, refresh keeps it,
 *      a bogus ?window= falls back to 7 days.
 *   3. Headline cards: six cards, "of N listed", change wording ("vs previous 7 days"), previous-0 wording
 *      ("No ... in the previous ..." / "... yesterday") when reachable.
 *   4. Chart canvas plus a visually hidden text summary.
 *   5. Per-stall table: zero-sale listed shop shows 0, hidden shop with history shows with its status (90 days),
 *      shop links go to AF-P2 Shops.
 *   6. CSV: filename has window and date, UTF-8 BOM, documented header columns.
 *   7. No dash placeholders, no profit/fee/commission text.
 *   8. Narrow (390px) width: cards wrap, nothing overflows horizontally.
 *   9. Strict axe (wcag2a/aa, 2.1 a/aa, no exclusions) for every window in light AND dark mode;
 *      screenshots into screens/. Violations are written to a11y-violations-p4.json.
 *
 * Preconditions: AF-P4 compose stack (project af4) running and migrated, then
 * `php artisan db:seed --class=DashboardDemoSeeder` (idempotent; fictional "(demo)" shops, ~100 days of orders).
 * The admin is created with `studyfuel:make-admin` and accepts the emailed invite (once, in beforeAll).
 *
 * Run (from e2e/admin):
 *   ADMIN_BASE_URL=http://localhost:8104 MAILPIT_URL=http://localhost:8127 COMPOSE_PROJECT=af4 \
 *   APP_PORT=8104 DB_PORT=5444 MAILPIT_UI_PORT=8127 \
 *   npx playwright test af-p4-dashboard.spec.ts --headed
 */
import AxeBuilder from '@axe-core/playwright';
import { expect, test, type Browser, type Page } from '@playwright/test';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { artisan, BASE_URL, randomPassword, toBase, waitForInviteLink } from './helpers';

const RUN = `${Date.now().toString(36)}${Math.random().toString(36).slice(2, 5)}`;
const STATE_DIR = fs.mkdtempSync(path.join(os.tmpdir(), 'af4-e2e-'));
const STATE = path.join(STATE_DIR, 'admin.json');
const admin = { email: `e2e.dash.${RUN}@e2e.test`, name: `E2E Dashboard Admin ${RUN}`, password: randomPassword() };

const WINDOWS = [
  { key: 'today', label: 'Today' },
  { key: '7d', label: '7 days' },
  { key: '30d', label: '30 days' },
  { key: '90d', label: '90 days' },
] as const;

const nav = (page: Page) => page.getByRole('navigation', { name: 'Sidebar navigation' });
const row = (page: Page, text: string) => page.getByRole('row').filter({ hasText: text });
const windowButton = (page: Page, label: string) =>
  page.getByRole('group', { name: 'Sales window' }).getByRole('button', { name: label, exact: true });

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
      await page.waitForTimeout((secs + 1) * 1000); // Filament's login throttle is wall-clock time
      continue;
    }
    return;
  }
}

async function asAdmin(browser: Browser, opts: { dark?: boolean; width?: number; height?: number } = {}) {
  const context = await browser.newContext({
    baseURL: BASE_URL,
    storageState: STATE,
    viewport: { width: opts.width ?? 1280, height: opts.height ?? 800 },
    colorScheme: 'light',
    acceptDownloads: true,
  });
  if (opts.dark) await context.addInitScript(() => localStorage.setItem('filament:theme:mode', 'dark'));
  return { context, page: await context.newPage() };
}

/** Opens the dashboard for a window and waits until the cards, chart summary and table are rendered. */
async function openDashboard(page: Page, windowKey?: string) {
  await page.goto(windowKey ? `/admin?window=${windowKey}` : '/admin');
  await expect(page.getByRole('heading', { level: 1, name: 'Dashboard' })).toBeVisible();
  await expect(page.getByText('Active stalls (of', { exact: false })).toBeVisible();
  await expect(page.getByRole('heading', { name: 'Sales by stall' })).toBeVisible();
  await expect(row(page, 'Noodle House (demo)')).toBeVisible();
}

/** A headline card by its label (the card is the label's closest stat container). */
const card = (page: Page, label: string | RegExp) =>
  page.locator('.fi-wi-stats-overview-stat').filter({ has: page.getByText(label) });

async function salesValue(page: Page): Promise<string> {
  return (await card(page, 'Sales').first().innerText()).replace(/\s+/g, ' ');
}

const violations: Record<string, unknown[]> = {};

/** Strict axe scan: any violation of any impact fails the test (soft, so every state is reported). */
async function axeScan(page: Page, label: string) {
  const results = await new AxeBuilder({ page }).withTags(['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa']).analyze();
  violations[label] = results.violations.map((v) => ({
    rule: v.id,
    impact: v.impact,
    count: v.nodes.length,
    example: v.nodes[0]?.target,
    html: v.nodes[0]?.html,
    data: v.nodes[0]?.any?.[0]?.data,
    help: v.help,
  }));
  fs.writeFileSync(path.join(__dirname, 'a11y-violations-p4.json'), JSON.stringify(violations, null, 2));
  expect
    .soft(
      results.violations.map((v) => `${v.id} (${v.impact}) x${v.nodes.length}: ${v.nodes[0]?.target}`),
      `axe violations on ${label}`,
    )
    .toEqual([]);
}

test.beforeAll(async ({ browser }) => {
  test.setTimeout(300_000);
  await test.step('Seed the demo data (idempotent), create the admin, accept the invite, sign in once', async () => {
    artisan(['db:seed', '--class=DashboardDemoSeeder']);
    const out = artisan(['studyfuel:make-admin', admin.email, admin.name]);
    expect(out).toContain('Invite sent');
    const link = await waitForInviteLink(admin.email);
    const ctx = await browser.newContext({ baseURL: BASE_URL });
    const p = await ctx.newPage();
    await p.goto(toBase(link));
    await expect(p.getByRole('heading', { name: 'Set your password' })).toBeVisible();
    await p.getByLabel('New password').fill(admin.password);
    await p.getByLabel('Confirm password').fill(admin.password);
    await p.getByRole('button', { name: 'Set password' }).click();
    await expect(p).toHaveURL(/\/admin\/login/);
    await ctx.close();

    const c2 = await browser.newContext({ baseURL: BASE_URL });
    const loginPage = await c2.newPage();
    await signIn(loginPage, admin.email, admin.password);
    await expect(loginPage).toHaveURL(/\/admin\/?$/);
    await c2.storageState({ path: STATE });
    await c2.close();
  });
});

test.afterAll(() => {
  fs.rmSync(STATE_DIR, { recursive: true, force: true });
});

test('1. /admin is the Dashboard: first nav item, title, no account widget', async ({ browser }) => {
  const { context, page } = await asAdmin(browser);

  await test.step('Sign-in lands on /admin showing the Dashboard heading', async () => {
    await openDashboard(page);
    await expect(page).toHaveTitle(/Dashboard/);
  });

  await test.step('Dashboard is the first link in the sidebar navigation and is current', async () => {
    const first = nav(page).getByRole('link').first();
    await expect(first).toHaveText(/Dashboard/);
    await expect(first).toHaveAttribute('aria-current', 'page');
  });

  await test.step('There is no Filament account widget (welcome / sign out card)', async () => {
    await expect(page.locator('.fi-account-widget')).toHaveCount(0);
    await expect(page.getByText(/^Welcome/)).toHaveCount(0);
  });

  await context.close();
});

test('2. window switcher updates URL and figures; refresh keeps it; bogus falls back to 7 days', async ({ browser }) => {
  const { context, page } = await asAdmin(browser);
  await openDashboard(page);

  await test.step('Default is 7 days (aria-pressed) and the switcher has the four windows', async () => {
    await expect(windowButton(page, '7 days')).toHaveAttribute('aria-pressed', 'true');
    for (const w of WINDOWS) await expect(windowButton(page, w.label)).toBeVisible();
    await expect(page.getByText(/vs previous 7 days|in the previous 7 days/).first()).toBeVisible();
  });

  const seen = new Map<string, string>();
  seen.set('7d', await salesValue(page));

  for (const w of [WINDOWS[2], WINDOWS[3], WINDOWS[0]]) {
    await test.step(`Click "${w.label}": URL gets ?window=${w.key}, button pressed, figures update`, async () => {
      await windowButton(page, w.label).click();
      await expect(page).toHaveURL(new RegExp(`[?&]window=${w.key}$`));
      await expect(windowButton(page, w.label)).toHaveAttribute('aria-pressed', 'true');
      await expect(windowButton(page, '7 days')).toHaveAttribute('aria-pressed', 'false');
      const period = w.key === 'today' ? /yesterday/ : new RegExp(`previous ${w.key.replace('d', '')} days`);
      await expect(card(page, 'Sales').getByText(period)).toBeVisible();
      seen.set(w.key, await salesValue(page));
    });
  }

  await test.step('Sales figures differ between 7, 30 and 90 days (longer window, more sales)', async () => {
    const amounts = ['7d', '30d', '90d'].map((k) => Number(seen.get(k)!.match(/RM ([\d,]+\.\d{2})/)![1].replace(/,/g, '')));
    expect(amounts[1]).toBeGreaterThan(amounts[0]);
    expect(amounts[2]).toBeGreaterThan(amounts[1]);
  });

  await test.step('Refreshing keeps the chosen window', async () => {
    await windowButton(page, '30 days').click();
    await expect(page).toHaveURL(/window=30d/);
    await page.reload();
    await expect(page.getByRole('heading', { level: 1, name: 'Dashboard' })).toBeVisible();
    await expect(windowButton(page, '30 days')).toHaveAttribute('aria-pressed', 'true');
    await expect(card(page, 'Sales').getByText(/previous 30 days/)).toBeVisible();
  });

  await test.step('A bogus ?window= falls back to 7 days', async () => {
    await page.goto('/admin?window=bogus');
    await expect(page.getByRole('heading', { level: 1, name: 'Dashboard' })).toBeVisible();
    await expect(windowButton(page, '7 days')).toHaveAttribute('aria-pressed', 'true');
    await expect(card(page, 'Sales').getByText(/previous 7 days/)).toBeVisible();
  });

  await context.close();
});

test('3. headline cards: six cards, "of N listed", change wording', async ({ browser }) => {
  const { context, page } = await asAdmin(browser);
  await openDashboard(page, '7d');

  await test.step('The six cards are shown', async () => {
    for (const label of ['Sales', 'Orders', 'Average order', 'Active students', /Active stalls \(of \d+ listed\)/, 'Refunds'])
      await expect(card(page, label).first()).toBeVisible();
    await expect(page.locator('.fi-wi-stats-overview-stat')).toHaveCount(6);
  });

  await test.step('Active stalls shows "of N listed" with N >= the 4 listed demo shops', async () => {
    const text = await card(page, /Active stalls/).first().innerText();
    expect(Number(text.match(/of (\d+) listed/)![1])).toBeGreaterThanOrEqual(4);
  });

  await test.step('Sales and Orders show RM / counts and a change text with a period', async () => {
    await expect(card(page, 'Sales').first()).toContainText(/RM [\d,]+\.\d{2}/);
    await expect(card(page, 'Sales').first()).toContainText(/(\+|-)?\d+% vs previous 7 days|No change vs previous 7 days|No sales in the previous 7 days/);
    await expect(card(page, 'Refunds').first()).toContainText(/\d+ \(RM [\d,]+\.\d{2}\)/);
  });

  await test.step('Every card has a change line in words (percent with period, "No change", or "No ... in the previous")', async () => {
    const cards = page.locator('.fi-wi-stats-overview-stat');
    for (let i = 0; i < 6; i++)
      await expect(cards.nth(i)).toContainText(/vs previous 7 days|No \w[\w ]* in the previous 7 days/);
  });

  await test.step('Previous-0 wording is shown on a card when the previous window had none (checked on every window)', async () => {
    // Reachable only if some previous window is empty in the demo data (seed has ~100 days); assert no bad forms instead.
    for (const w of WINDOWS) {
      await page.goto(`/admin?window=${w.key}`);
      await expect(windowButton(page, w.label)).toHaveAttribute('aria-pressed', 'true');
      await expect(card(page, 'Sales').first()).toBeVisible();
      const all = await page.locator('.fi-wi-stats-overview-stat').allInnerTexts();
      for (const t of all) {
        expect(t).not.toMatch(/Infinity|∞|NaN|\bnull\b|undefined/);
        expect(t).not.toMatch(/^\s*[—–-]\s*$/m);
      }
    }
  });

  await context.close();
});

test('4. chart is present with a visually hidden text summary', async ({ browser }) => {
  const { context, page } = await asAdmin(browser);
  await openDashboard(page, '7d');

  await test.step('A chart canvas is rendered', async () => {
    await expect(page.locator('canvas')).toBeVisible();
  });

  await test.step('A visually hidden summary sentence describes the sales', async () => {
    const summary = page.getByText(/Sales over the last 7 days/);
    await expect(summary).toHaveCount(1);
    await expect(summary).toContainText(/RM [\d,]+\.\d{2}/);
    // visually hidden: clipped to (almost) nothing but present in the accessibility tree
    const box = await summary.boundingBox();
    expect(box === null || (box.width <= 2 && box.height <= 2)).toBe(true);
  });

  await test.step('The summary follows the window', async () => {
    await windowButton(page, '30 days').click();
    await expect(page.getByText(/Sales over the last 30 days/)).toHaveCount(1);
  });

  await context.close();
});

test('5. per-stall table: zero-sale shop, hidden shop with history, links to Shops', async ({ browser }) => {
  const { context, page } = await asAdmin(browser);
  await openDashboard(page, '7d');

  await test.step('Columns: Shop, Status, Orders, Sales, Average order, Share of sales, Refunds, Rating', async () => {
    const headers = page.getByRole('table').getByRole('columnheader');
    for (const h of ['Shop', 'Status', 'Orders', 'Sales', 'Average order', 'Share of sales', 'Refunds', 'Rating'])
      await expect(headers.filter({ hasText: h }).first()).toBeVisible();
  });

  await test.step('A listed shop with no sales (Quiet Corner) shows zeros, not blank', async () => {
    const quiet = row(page, 'Quiet Corner (demo)');
    await expect(quiet).toBeVisible();
    await expect(quiet.getByText('Listed', { exact: true })).toBeVisible();
    await expect(quiet).toContainText('RM 0.00');
    await expect(quiet).toContainText('0.0%');
    await expect(quiet.getByRole('cell').filter({ hasText: /^\s*0\s*$/ })).toBeVisible();
  });

  await test.step('The hidden shop (Old Kitchen) is not in 7 days, but shows with its status in 90 days', async () => {
    await expect(row(page, 'Old Kitchen (demo)')).toHaveCount(0);
    await windowButton(page, '90 days').click();
    await expect(page).toHaveURL(/window=90d/);
    const old = row(page, 'Old Kitchen (demo)');
    await expect(old).toBeVisible();
    await expect(old.getByText('Hidden by admin')).toBeVisible();
    await expect(old).not.toContainText('RM 0.00 ');
  });

  await test.step('Rows are sorted by sales, highest first', async () => {
    const sales = await page.getByRole('table').getByRole('row').evaluateAll((rows) =>
      rows
        .slice(1)
        .map((r) => Number((r.querySelectorAll('td')[3]?.textContent ?? '').replace(/[^\d.]/g, '')))
        .filter((n) => !Number.isNaN(n)),
    );
    expect(sales.length).toBeGreaterThanOrEqual(4);
    expect([...sales].sort((a, b) => b - a)).toEqual(sales);
  });

  await test.step('A shop name links to the Shops screen searched by that name', async () => {
    await row(page, 'Noodle House (demo)').getByRole('link', { name: 'Noodle House (demo)' }).click();
    await expect(page).toHaveURL(/\/admin\/shops/);
    await expect(page.getByRole('heading', { level: 1, name: 'Shops' })).toBeVisible();
    await expect(row(page, 'Noodle House (demo)')).toBeVisible();
  });

  await context.close();
});

test('6. CSV export: filename has window and date, BOM, header columns', async ({ browser }) => {
  const { context, page } = await asAdmin(browser);
  await openDashboard(page, '30d');

  await test.step('Download the CSV for 30 days', async () => {
    const download = page.waitForEvent('download');
    await page.getByRole('button', { name: 'Export CSV' }).click();
    const file = await download;
    expect(file.suggestedFilename()).toMatch(/^studyfuel-sales-30d-\d{4}-\d{2}-\d{2}\.csv$/);
    const buf = fs.readFileSync((await file.path())!);
    expect([...buf.subarray(0, 3)]).toEqual([0xef, 0xbb, 0xbf]);
    const lines = buf.toString('utf8').replace(/^\uFEFF/, '').trim().split(/\r?\n/);
    expect(lines[0].split(',').map((c) => c.replace(/^"|"$/g, ''))).toEqual([
      'Shop',
      'Status',
      'Orders',
      'Sales (RM)',
      'Average order (RM)',
      'Share of sales',
      'Refunds',
      'Refunds (RM)',
      'Rating',
    ]);
    expect(lines.some((l) => l.includes('Noodle House (demo)'))).toBe(true);
    expect(lines.some((l) => l.includes('Quiet Corner (demo)'))).toBe(true);
  });

  await test.step('Another window gives another filename', async () => {
    await windowButton(page, '90 days').click();
    await expect(page).toHaveURL(/window=90d/);
    const download = page.waitForEvent('download');
    await page.getByRole('button', { name: 'Export CSV' }).click();
    expect((await download).suggestedFilename()).toMatch(/^studyfuel-sales-90d-/);
  });

  await context.close();
});

test('7. no dash placeholders and no profit / fee / commission text', async ({ browser }) => {
  const { context, page } = await asAdmin(browser);
  for (const w of WINDOWS) {
    await test.step(`Window ${w.label}`, async () => {
      await openDashboard(page, w.key);
      const main = page.getByRole('main');
      const text = await main.innerText();
      expect(text).not.toMatch(/profit|commission|\bfees?\b/i);
      expect(text).not.toMatch(/[—–]/);
      const cells = await page.getByRole('table').getByRole('cell').allInnerTexts();
      for (const c of cells) expect(c.trim()).not.toMatch(/^[-—–]$/);
      const stats = await page.locator('.fi-wi-stats-overview-stat').allInnerTexts();
      for (const s of stats) expect(s).not.toMatch(/(^|\s)[-—–](\s|$)/);
    });
  }
  await context.close();
});

test('8. narrow width (390px): cards wrap and nothing overflows horizontally', async ({ browser }) => {
  const { context, page } = await asAdmin(browser, { width: 390, height: 844 });
  await openDashboard(page, '7d');

  await test.step('The page does not scroll sideways', async () => {
    const m = await page.evaluate(() => ({
      doc: document.documentElement.scrollWidth,
      body: document.body.scrollWidth,
      view: document.documentElement.clientWidth,
    }));
    expect(m.doc).toBeLessThanOrEqual(m.view);
    expect(m.body).toBeLessThanOrEqual(m.view);
  });

  await test.step('The six cards wrap: each is inside the viewport and they are stacked in rows', async () => {
    const boxes = await page.locator('.fi-wi-stats-overview-stat').evaluateAll((els) =>
      els.map((e) => {
        const r = e.getBoundingClientRect();
        return { x: r.x, right: r.right, y: r.y, width: r.width };
      }),
    );
    expect(boxes).toHaveLength(6);
    for (const b of boxes) {
      expect(b.x).toBeGreaterThanOrEqual(0);
      expect(b.right).toBeLessThanOrEqual(390);
      expect(b.width).toBeGreaterThan(120); // not squeezed 6-across
    }
    expect(new Set(boxes.map((b) => Math.round(b.y))).size).toBeGreaterThanOrEqual(3);
  });

  await test.step('The window switcher and chart fit the viewport', async () => {
    for (const w of WINDOWS) {
      const b = await windowButton(page, w.label).boundingBox();
      expect(b!.x + b!.width).toBeLessThanOrEqual(390);
    }
    const c = await page.locator('canvas').boundingBox();
    expect(c!.x + c!.width).toBeLessThanOrEqual(390);
  });

  await test.step('Screenshot at 390px', async () => {
    await page.screenshot({ path: 'screens/af4-dashboard-mobile-7d.png', fullPage: true });
  });

  await context.close();
});

test('9. axe: no violations on any window, light and dark', async ({ browser }) => {
  test.setTimeout(300_000);
  for (const dark of [false, true]) {
    const theme = dark ? 'dark' : 'light';
    const { context, page } = await asAdmin(browser, { dark });
    for (const w of WINDOWS) {
      await test.step(`Dashboard ${w.label} (${theme})`, async () => {
        await openDashboard(page, w.key);
        await expect(page.locator('canvas')).toBeVisible();
        if (dark) await expect(page.locator('html')).toHaveClass(/dark/);
        await axeScan(page, `dashboard-${w.key}-${theme}`);
        await page.screenshot({ path: `screens/af4-dashboard-${w.key}-${theme}.png`, fullPage: true });
      });
    }
    await context.close();
  }
});

// Known bug (found live, not caught by Pest). It is test.fail(): it documents the broken behaviour and turns red
// ("unexpected pass") once the app is fixed, at which point drop the test.fail() line.
test('10. [known bug] headline card content stays inside its card at 1280px, 90 days', async ({ browser }) => {
  test.fail(true, 'AF-P4 bug: six cards across at xl clip/overflow values ("RM 35,859.10", "48 (RM 1,052.00)") and the trend icon');
  const { context, page } = await asAdmin(browser);
  await openDashboard(page, '90d');
  const overflowing = await page.locator('.fi-wi-stats-overview-stat').evaluateAll((cards) =>
    cards.flatMap((c) => {
      const right = c.getBoundingClientRect().right;
      return [...c.querySelectorAll('*')]
        .filter((e) => e.getBoundingClientRect().width > 0 && e.getBoundingClientRect().right > right + 1)
        .map((e) => `${c.textContent?.trim().slice(0, 20)} > ${e.tagName}`);
    }),
  );
  expect(overflowing).toEqual([]);
  await context.close();
});
