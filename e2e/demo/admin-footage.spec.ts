/**
 * Admin demo footage S15 (order search), S16 (refund), S17 (platform dashboard).
 * Run by tools/demo-footage/record.mjs, which resets the database first and passes:
 *   ADMIN_BASE_URL, ADMIN_EMAIL, ADMIN_PASSWORD, FOOTAGE_OUT (scratch dir), SHOT (S15|S16|S17), REFUND_CODE (S16).
 * Login happens in a throwaway context; the recorded context starts on the start screen. The raw .webm and the
 * seconds to cut from its start (page creation to "start screen ready") are written to FOOTAGE_OUT as Sxx.webm / Sxx.offset.
 * Pace: 1920x1080 viewport, recordVideo.size 1920x1080, still head and tail >= 1.6 s.
 */
import { chromium, expect, test, type Page } from '@playwright/test';
import fs from 'node:fs';
import path from 'node:path';

const BASE = process.env.ADMIN_BASE_URL ?? 'http://localhost:8106';
const OUT = process.env.FOOTAGE_OUT ?? path.join(__dirname, 'out');
const SHOT = process.env.SHOT ?? '';
const SIZE = { width: 1920, height: 1080 };
const HEAD = 1600;
const TAIL = 1600;
const STATE = path.join(OUT, 'admin-state.json');

async function slowMouseScroll(page: Page, dy: number, ms: number) {
  const steps = 30;
  for (let i = 0; i < steps; i++) {
    await page.mouse.wheel(0, dy / steps);
    await page.waitForTimeout(ms / steps);
  }
}

/** Types like a person: visible characters, ~70 ms apart. */
async function typeSlowly(page: Page, locator: ReturnType<Page['locator']>, text: string) {
  await locator.click();
  await locator.pressSequentially(text, { delay: 70 });
}

async function record(startPath: string, actions: (page: Page) => Promise<void>) {
  fs.mkdirSync(OUT, { recursive: true });
  const browser = await chromium.launch();
  try {
    const login = await browser.newContext({ baseURL: BASE, viewport: SIZE });
    const lp = await login.newPage();
    await lp.goto('/admin/login');
    await lp.getByRole('textbox', { name: 'Email address' }).fill(process.env.ADMIN_EMAIL!);
    await lp.getByRole('textbox', { name: 'Password' }).fill(process.env.ADMIN_PASSWORD!);
    await lp.getByRole('button', { name: 'Sign in' }).click();
    await lp.waitForURL((u) => !u.pathname.includes('/login')); // the login page has an h1 too
    await expect(lp.getByRole('heading', { level: 1 })).toBeVisible();
    await login.storageState({ path: STATE });
    await login.close();

    const t0 = Date.now();
    const context = await browser.newContext({
      baseURL: BASE,
      viewport: SIZE,
      storageState: STATE,
      colorScheme: 'light',
      recordVideo: { dir: path.join(OUT, `${SHOT}-raw`), size: SIZE },
    });
    const page = await context.newPage();
    await page.goto(startPath);
    await expect(page.getByRole('heading', { level: 1 })).toBeVisible();
    await page.waitForLoadState('networkidle');
    const offset = (Date.now() - t0) / 1000;
    await page.waitForTimeout(HEAD);
    await actions(page);
    await page.waitForTimeout(TAIL);
    const video = page.video()!;
    await context.close();
    fs.copyFileSync(await video.path(), path.join(OUT, `${SHOT}.webm`));
    fs.writeFileSync(path.join(OUT, `${SHOT}.offset`), offset.toFixed(2));
  } finally {
    await browser.close();
  }
}

test('S15 admin finds an order', async () => {
  test.skip(SHOT !== 'S15');
  await record('/admin/orders', async (page) => {
    const search = page.getByRole('searchbox', { name: 'Search', exact: true });
    await typeSlowly(page, search, 'SF-LUNCH2');
    const row = page.getByRole('row').filter({ hasText: 'SF-LUNCH2' });
    await expect(row).toBeVisible();
    await expect(page.getByRole('table').getByRole('row')).toHaveCount(2);
    await page.waitForTimeout(1200);
    await row.getByRole('link', { name: 'View' }).click();
    await expect(page.getByRole('heading', { level: 1 })).toContainText('SF-LUNCH2');
    await page.waitForTimeout(1400);
  });
});

test('S16 admin refunds an order', async () => {
  test.skip(SHOT !== 'S16');
  const code = process.env.REFUND_CODE!;
  await record('/admin/orders', async (page) => {
    await typeSlowly(page, page.getByRole('searchbox', { name: 'Search', exact: true }), code);
    const row = page.getByRole('row').filter({ hasText: code });
    await expect(row).toBeVisible();
    await row.getByRole('link', { name: 'View' }).click();
    await expect(page.getByRole('heading', { level: 1 })).toContainText(code);
    await page.waitForTimeout(1000);
    await page.getByRole('button', { name: 'Refund…' }).click();
    const modal = page.getByRole('dialog');
    await expect(modal.getByRole('heading', { name: 'Refund this order' })).toBeVisible();
    const reason = modal.getByRole('textbox').first();
    if (await reason.isVisible()) await typeSlowly(page, reason, 'Stall closed early');
    await page.waitForTimeout(1400); // the confirm dialog stays on screen
    await modal.getByRole('button', { name: /^Refund RM/ }).click();
    await expect(page.getByText('Refunded', { exact: true }).first()).toBeVisible({ timeout: 45_000 }); // the refund call is slow in the dev container
    await page.waitForTimeout(1200);
  });
});

test('S17 admin reads the platform dashboard', async () => {
  test.skip(SHOT !== 'S17');
  await record('/admin', async (page) => {
    await page.waitForTimeout(1800);
    await slowMouseScroll(page, 520, 2600);
    await page.waitForTimeout(1600);
  });
});
