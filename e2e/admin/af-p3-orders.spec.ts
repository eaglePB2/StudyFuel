/**
 * Feature:  AdminFuel AF-P3 Orders (Filament panel at /admin: Sales > Orders, order view, Refund..., CSV)
 * Spec:     docs/admin/af-p3-orders.md (Panel screens, Tests > Playwright); notes: docs/admin/af-p3-notes.md
 * Written:  2026-12-09
 * Dev URL:  ADMIN_BASE_URL (AF-P3 stack: http://localhost:8103), Mailpit API MAILPIT_URL (http://localhost:8126)
 *
 * Scenarios
 *   1. Search an order by code in the Orders table (default filter "Paid and later" is active).
 *   2. Refund a fresh paid order with a reason: status Refunded, audit entry order.refunded, student email in Mailpit.
 *   3. A refund the fake gateway fails (code SF-FAILxx): the error is shown, the order and audit log stay unchanged.
 *   4. Export the CSV: UTF-8 BOM and the documented header columns.
 *   5. Strict axe (wcag2a/aa, 2.1 a/aa) on Orders list, order view and Refund modal, light AND dark mode.
 *      Violations are written to a11y-violations-p3.json.
 *   6. AF-P3-PAY-002: a paid order without a payment capture id (`--no-capture`) shows the "can't be refunded here"
 *      notice and no Refund... button; a normal paid order shows no notice. Strict axe, light AND dark.
 *
 * Preconditions: the AF-P3 compose stack (project af3) is running, migrated and seeded (`php artisan db:seed`),
 * PAYMENT_DRIVER=fake, dev hooks enabled (local env), queue worker + Mailpit up. The admin is created with
 * `studyfuel:make-admin` and accepts the emailed invite (once, in beforeAll). Orders are created per run with
 * `studyfuel:demo-refunded-order --refundable [--fail]`, so the spec is re-runnable; reasons carry a run suffix.
 *
 * Run (from e2e/admin):
 *   ADMIN_BASE_URL=http://localhost:8103 MAILPIT_URL=http://localhost:8126 COMPOSE_PROJECT=af3 \
 *   APP_PORT=8103 DB_PORT=5443 MAILPIT_UI_PORT=8126 ADMINER_PORT=8183 \
 *   npx playwright test af-p3-orders.spec.ts --headed
 */
import AxeBuilder from '@axe-core/playwright';
import { expect, test, type Browser, type Page } from '@playwright/test';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { artisan, BASE_URL, randomPassword, toBase, waitForInviteLink } from './helpers';

const MAILPIT = process.env.MAILPIT_URL ?? 'http://localhost:8126';
const RUN = `${Date.now().toString(36)}${Math.random().toString(36).slice(2, 5)}`;
const STATE_DIR = fs.mkdtempSync(path.join(os.tmpdir(), 'af3-e2e-'));
const STATE = path.join(STATE_DIR, 'admin.json');
const admin = { email: `e2e.orders.${RUN}@e2e.test`, name: `E2E Orders Admin ${RUN}`, password: randomPassword() };

const nav = (page: Page) => page.getByRole('navigation', { name: 'Sidebar navigation' });

/** Creates a paid order through the dev hook and returns its code (e.g. SF-6E5UUZ or SF-FAIL22). */
function makeOrder(fail = false, noCapture = false): string {
  const out = artisan([
    'studyfuel:demo-refunded-order',
    '--refundable',
    ...(fail ? ['--fail'] : []),
    ...(noCapture ? ['--no-capture'] : []),
  ]);
  const code = out.match(/(SF-[A-Z0-9]+):/)?.[1];
  if (!code) throw new Error(`demo hook printed no order code: ${out}`);
  return code;
}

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

async function asAdmin(browser: Browser, opts: { dark?: boolean } = {}) {
  const context = await browser.newContext({
    baseURL: BASE_URL,
    storageState: STATE,
    viewport: { width: 1280, height: 800 },
    colorScheme: 'light',
    acceptDownloads: true,
  });
  if (opts.dark) await context.addInitScript(() => localStorage.setItem('filament:theme:mode', 'dark'));
  return { context, page: await context.newPage() };
}

const row = (page: Page, text: string) => page.getByRole('row').filter({ hasText: text });

async function openOrders(page: Page) {
  await page.goto('/admin');
  await nav(page).getByRole('link', { name: 'Orders' }).click();
  await expect(page.getByRole('heading', { level: 1, name: 'Orders' })).toBeVisible();
  await expect(page.getByRole('table').first()).toBeVisible();
}

/** Filters the table by text and waits until Livewire applied it (header row + exactly one match). */
async function searchTable(page: Page, text: string) {
  await page.getByRole('searchbox', { name: 'Search', exact: true }).fill(text);
  await expect(page.getByRole('table').getByRole('row')).toHaveCount(2);
}

async function openOrderView(page: Page, code: string) {
  await openOrders(page);
  await searchTable(page, code);
  await row(page, code).getByRole('link', { name: 'View' }).click();
  await expect(page.getByRole('heading', { level: 1 })).toContainText(code);
}

interface MailMessage {
  Subject: string;
  Text: string;
  HTML: string;
}

async function waitForMail(subject: string): Promise<MailMessage> {
  const deadline = Date.now() + 100_000;
  while (Date.now() < deadline) {
    const res = await fetch(`${MAILPIT}/api/v1/search?query=${encodeURIComponent(`subject:"${subject}"`)}`);
    const body = (await res.json()) as { messages: { ID: string; Subject: string }[] };
    const hit = body.messages?.find((m) => m.Subject === subject);
    if (hit) return (await (await fetch(`${MAILPIT}/api/v1/message/${hit.ID}`)).json()) as MailMessage;
    await new Promise((r) => setTimeout(r, 1000));
  }
  throw new Error(`No mail with subject "${subject}" within 100s`);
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
  fs.writeFileSync(path.join(__dirname, 'a11y-violations-p3.json'), JSON.stringify(violations, null, 2));
  expect
    .soft(
      results.violations.map((v) => `${v.id} (${v.impact}) x${v.nodes.length}: ${v.nodes[0]?.target}`),
      `axe violations on ${label}`,
    )
    .toEqual([]);
}

test.beforeAll(async ({ browser }) => {
  test.setTimeout(300_000);
  await test.step('Create the admin with studyfuel:make-admin, accept the invite, sign in once', async () => {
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
    await expect(loginPage).toHaveURL(/\/admin(\/partners)?\/?$/);
    await c2.storageState({ path: STATE });
    await c2.close();
  });
});

test.afterAll(() => {
  fs.rmSync(STATE_DIR, { recursive: true, force: true });
});

test('1. search an order by code in the Orders table', async ({ browser }) => {
  const code = makeOrder();
  const { context, page } = await asAdmin(browser);

  await test.step('Open Orders from the Sales navigation', async () => {
    await openOrders(page);
  });

  await test.step('The default filter is "Paid and later": the paid order is listed', async () => {
    await expect(page.getByRole('searchbox', { name: 'Search', exact: true })).toBeVisible();
    await searchTable(page, code);
    await expect(row(page, code)).toBeVisible();
    await expect(row(page, code).getByText('Paid', { exact: true })).toBeVisible();
  });

  await test.step('A code that does not exist shows the empty state', async () => {
    await page.getByRole('searchbox', { name: 'Search', exact: true }).fill(`${code}-nope`);
    await expect(page.getByRole('heading', { name: 'No orders', level: 2 })).toBeVisible();
  });

  await context.close();
});

test('2. refund a paid order with a reason: Refunded, audit entry, student email', async ({ browser }) => {
  test.setTimeout(240_000);
  const code = makeOrder();
  const reason = `Stall closed early ${RUN}`;
  const { context, page } = await asAdmin(browser);

  await test.step('Open the order view', async () => {
    await openOrderView(page, code);
    await expect(page.getByText('Paid', { exact: true }).first()).toBeVisible();
  });

  await test.step('Refund... modal shows the amount and a confirm label "Refund RM x.xx"', async () => {
    await page.getByRole('button', { name: 'Refund…' }).click();
    const modal = page.getByRole('dialog');
    await expect(modal.getByRole('heading', { name: 'Refund this order' })).toBeVisible();
    await expect(modal.getByRole('button', { name: /^Refund RM \d+\.\d{2}$/ })).toBeVisible();
  });

  await test.step('A reason shorter than 5 characters keeps the modal open', async () => {
    const modal = page.getByRole('dialog');
    await modal.getByRole('textbox', { name: 'Reason' }).fill('no');
    await modal.getByRole('button', { name: /^Refund RM/ }).click();
    await expect(modal.getByRole('button', { name: /^Refund RM/ })).toBeVisible();
  });

  await test.step('Confirm with a valid reason', async () => {
    const modal = page.getByRole('dialog');
    await modal.getByRole('textbox', { name: 'Reason' }).fill(reason);
    await modal.getByRole('button', { name: /^Refund RM/ }).click();
    await expect(page.getByText('Order refunded')).toBeVisible();
    await expect(page.getByText('Refunded', { exact: true }).first()).toBeVisible();
    await expect(page.getByText(reason).first()).toBeVisible();
    await expect(page.getByRole('button', { name: 'Refund…' })).toBeHidden();
  });

  await test.step('The Orders table shows status Refunded', async () => {
    await openOrders(page);
    await expect(row(page, code).getByText('Refunded', { exact: true })).toBeVisible();
  });

  await test.step('The Audit log has order.refunded for this order by this admin', async () => {
    await nav(page).getByRole('link', { name: 'Audit log' }).click();
    await expect(page.getByRole('heading', { level: 1, name: 'Audit log' })).toBeVisible();
    const entry = row(page, 'order.refunded').filter({ hasText: code });
    await expect(entry).toBeVisible();
    await expect(entry).toContainText(admin.name);
  });

  await test.step('The student email "Your StudyFuel order {code} was refunded" is in Mailpit', async () => {
    const mail = await waitForMail(`Your StudyFuel order ${code} was refunded`);
    const text = `${mail.Text}\n${mail.HTML}`;
    expect(text).toContain(code);
    expect(text).toContain(reason);
  });

  await context.close();
});

test('3. a failed refund shows the error and changes nothing', async ({ browser }) => {
  const code = makeOrder(true);
  expect(code).toMatch(/^SF-FAIL/);
  const { context, page } = await asAdmin(browser);

  await test.step('Try to refund the SF-FAIL order', async () => {
    await openOrderView(page, code);
    await page.getByRole('button', { name: 'Refund…' }).click();
    const modal = page.getByRole('dialog');
    await modal.getByRole('textbox', { name: 'Reason' }).fill(`Gateway will fail ${RUN}`);
    await modal.getByRole('button', { name: /^Refund RM/ }).click();
  });

  await test.step('The provider error is shown', async () => {
    await expect(
      page.getByText('The payment provider could not refund this order. Nothing was changed. Try again later.').first(),
    ).toBeVisible();
  });

  await test.step('The order is still Paid and refundable', async () => {
    await page.goto(page.url());
    await expect(page.getByRole('heading', { level: 1 })).toContainText(code);
    await expect(page.getByText('Paid', { exact: true }).first()).toBeVisible();
    await expect(page.getByText('Refunded', { exact: true })).toHaveCount(0);
    await expect(page.getByRole('button', { name: 'Refund…' })).toBeVisible();
  });

  await test.step('The Audit log has no order.refunded entry for it', async () => {
    await nav(page).getByRole('link', { name: 'Audit log' }).click();
    await expect(page.getByRole('heading', { level: 1, name: 'Audit log' })).toBeVisible();
    await expect(page.getByRole('table').first()).toBeVisible();
    await expect(row(page, 'order.refunded').filter({ hasText: code })).toHaveCount(0);
  });

  await context.close();
});

test('4. export the Orders CSV with a BOM and the documented columns', async ({ browser }) => {
  const code = makeOrder();
  const { context, page } = await asAdmin(browser);

  await test.step('Download the CSV of the filtered (default Paid and later) rows', async () => {
    await openOrders(page);
    const download = page.waitForEvent('download');
    await page.getByRole('button', { name: 'Export CSV' }).click();
    const file = await download;
    const buf = fs.readFileSync((await file.path())!);
    expect([...buf.subarray(0, 3)]).toEqual([0xef, 0xbb, 0xbf]);
    const lines = buf.toString('utf8').replace(/^\uFEFF/, '').trim().split(/\r?\n/);
    expect(lines[0].split(',').map((c) => c.replace(/^"|"$/g, ''))).toEqual([
      'Code',
      'Created',
      'Paid at',
      'Pickup at',
      'Status',
      'Shop',
      'Student name',
      'Student email',
      'Total (RM)',
      'Refunded at',
      'Refund reason',
    ]);
    expect(lines.filter((l) => l.includes(code))).toHaveLength(1); // the fresh order is exported once
  });

  await context.close();
});

test('5. axe: no violations on Orders list, order view and Refund modal, light and dark', async ({ browser }) => {
  test.setTimeout(240_000);
  const code = makeOrder();
  for (const dark of [false, true]) {
    const theme = dark ? 'dark' : 'light';
    const { context, page } = await asAdmin(browser, { dark });

    await test.step(`Orders list (${theme})`, async () => {
      await openOrders(page);
      await expect(row(page, code)).toBeVisible();
      if (dark) await expect(page.locator('html')).toHaveClass(/dark/);
      await axeScan(page, `orders-list-${theme}`);
      await page.screenshot({ path: `screens/af3-orders-list-${theme}.png`, fullPage: true });
    });

    await test.step(`Order view (${theme})`, async () => {
      await row(page, code).getByRole('link', { name: 'View' }).click();
      await expect(page.getByRole('heading', { level: 1 })).toContainText(code);
      await expect(page.getByRole('button', { name: 'Refund…' })).toBeVisible();
      await axeScan(page, `order-view-${theme}`);
      await page.screenshot({ path: `screens/af3-order-view-${theme}.png`, fullPage: true });
    });

    await test.step(`Refund modal (${theme})`, async () => {
      await page.getByRole('button', { name: 'Refund…' }).click();
      const modal = page.getByRole('dialog');
      await expect(modal.getByRole('button', { name: /^Refund RM/ })).toBeVisible();
      await axeScan(page, `refund-modal-${theme}`);
      await page.screenshot({ path: `screens/af3-refund-modal-${theme}.png`, fullPage: true });
    });

    await context.close();
  }
});

test('6. a paid order without a capture id shows the notice instead of Refund..., axe clean', async ({ browser }) => {
  test.setTimeout(240_000);
  const bareCode = makeOrder(false, true);
  const normalCode = makeOrder();
  const notice = (page: Page) => page.getByText("This order can't be refunded here");

  for (const dark of [false, true]) {
    const theme = dark ? 'dark' : 'light';
    const { context, page } = await asAdmin(browser, { dark });

    await test.step(`Capture-less order view (${theme}): notice shown, no Refund... button`, async () => {
      await openOrderView(page, bareCode);
      await expect(page.getByText('Paid', { exact: true }).first()).toBeVisible();
      await expect(notice(page)).toBeVisible();
      await expect(page.getByText("Refund it in the payment provider's dashboard.")).toBeVisible();
      await expect(page.getByRole('button', { name: 'Refund…' })).toBeHidden();
      if (dark) await expect(page.locator('html')).toHaveClass(/dark/);
      await axeScan(page, `order-view-no-capture-${theme}`);
    });

    await test.step(`A normal paid order (${theme}): Refund... button, no notice`, async () => {
      await openOrderView(page, normalCode);
      await expect(page.getByRole('button', { name: 'Refund…' })).toBeVisible();
      await expect(notice(page)).toHaveCount(0);
    });

    await context.close();
  }
});
