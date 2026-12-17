/**
 * Feature:  AdminFuel AF-P1 CORE branding of the Filament panel (one-line wordmark logo, favicon, teal primary, red danger)
 * Spec:     brand assets /brand/adminfuel-wordmark-line-on-light.svg (light), /brand/adminfuel-wordmark-line.svg (dark), /brand/adminfuel-mark.svg; AdminPanelProvider
 * Written:  2026-12-16
 * Dev URL:  ADMIN_BASE_URL (brand stack: http://127.0.0.1:18100), Mailpit API MAILPIT_URL (http://127.0.0.1:18125)
 *
 * Scenarios
 *   1. Login page: logo is the AdminFuel one-line wordmark (on-light file in light mode, cyan one in dark) and renders; favicon is adminfuel-mark.svg (not studyfuel-mark.svg).
 *   2. Dashboard: topbar logo is the AdminFuel wordmark (Filament renders both <img>, `dark:` classes hide one) and fits the topbar (height <= 2rem + 1px, not clipped).
 *   3. Primary submit button on login: white text on it is >= 4.5:1 (computed from styles), light and dark.
 *   4. Strict axe (wcag2a/aa, 2.1 a/aa, no exclusions) on login and dashboard, light and dark.
 *      Violations (any impact) are written to a11y-violations-brand.json.
 *   5. toHaveScreenshot of login and dashboard, light and dark (snapshots in af-p1-brand.spec.ts-snapshots/), plus the logo
 *      element alone on both pages (tight tolerance: the full-page 1% tolerance is larger than the logo).
 *      Dashboard figures are dynamic, so <main> and the user menu are masked; the topbar and sidebar are compared.
 *   Danger stays Filament red: the Delete-style colour is asserted on a danger token (hue check, scenario 6).
 *
 * Preconditions: compose stack running and migrated+seeded; no demo data needed. The admin is created with
 * `studyfuel:make-admin` and accepts the emailed invite (once, in beforeAll); one UI sign-in per run.
 *
 * Run (from e2e/admin):
 *   ADMIN_BASE_URL=http://127.0.0.1:18100 MAILPIT_URL=http://127.0.0.1:18125 COMPOSE_PROJECT=sfbrand \
 *   APP_PORT=18100 DB_PORT=15440 MAILPIT_UI_PORT=18125 ADMINER_PORT=18180 \
 *   npx playwright test af-p1-brand.spec.ts --headed
 */
import AxeBuilder from '@axe-core/playwright';
import { expect, test, type Browser, type Page } from '@playwright/test';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { artisan, BASE_URL, randomPassword, toBase, waitForInviteLink } from './helpers';

const RUN = `${Date.now().toString(36)}${Math.random().toString(36).slice(2, 5)}`;
const STATE = path.join(fs.mkdtempSync(path.join(os.tmpdir(), 'af1brand-e2e-')), 'admin.json');
const admin = { email: `e2e.brand.${RUN}@e2e.test`, name: `E2E Brand Admin ${RUN}`, password: randomPassword() };
const WORDMARK = { light: '/brand/adminfuel-wordmark-line-on-light.svg', dark: '/brand/adminfuel-wordmark-line.svg' } as const;
const MODES = ['light', 'dark'] as const;
type Mode = (typeof MODES)[number];

async function newPage(browser: Browser, mode: Mode, signedIn: boolean) {
  const context = await browser.newContext({
    baseURL: BASE_URL,
    storageState: signedIn ? STATE : undefined,
    viewport: { width: 1280, height: 800 },
    colorScheme: mode,
    reducedMotion: 'reduce',
  });
  // Filament reads `theme` from localStorage; the other key covers older builds.
  await context.addInitScript((m) => {
    localStorage.setItem('theme', m);
    localStorage.setItem('filament:theme:mode', m);
  }, mode);
  return { context, page: await context.newPage() };
}

async function openLogin(page: Page, mode: Mode) {
  await page.goto('/admin/login');
  await expect(page.getByRole('button', { name: 'Sign in' })).toBeVisible();
  await expect(page.locator('html')).toHaveClass(mode === 'dark' ? /dark/ : /^((?!dark).)*$/);
}

async function openDashboard(page: Page, mode: Mode) {
  await page.goto('/admin');
  await expect(page.getByRole('heading', { level: 1, name: 'Dashboard' })).toBeVisible();
  await expect(page.locator('html')).toHaveClass(mode === 'dark' ? /dark/ : /^((?!dark).)*$/);
}

const topbarLogo = (page: Page, mode: Mode) => page.locator(`.fi-topbar img[src="${WORDMARK[mode]}"]`);

/** Normalise any CSS colour (rgb, oklch, color-mix ...) to sRGB [r,g,b] through a canvas pixel. */
async function toRgb(page: Page, css: string): Promise<[number, number, number]> {
  return page.evaluate((c) => {
    const ctx = document.createElement('canvas').getContext('2d', { willReadFrequently: true })!;
    ctx.clearRect(0, 0, 1, 1);
    ctx.fillStyle = c;
    ctx.fillRect(0, 0, 1, 1);
    const [r, g, b] = ctx.getImageData(0, 0, 1, 1).data;
    return [r, g, b] as [number, number, number];
  }, css);
}

function luminance([r, g, b]: [number, number, number]) {
  const f = (v: number) => {
    const s = v / 255;
    return s <= 0.03928 ? s / 12.92 : ((s + 0.055) / 1.055) ** 2.4;
  };
  return 0.2126 * f(r) + 0.7152 * f(g) + 0.0722 * f(b);
}
const contrast = (a: [number, number, number], b: [number, number, number]) => {
  const [hi, lo] = [luminance(a), luminance(b)].sort((x, y) => y - x);
  return (hi + 0.05) / (lo + 0.05);
};

const violations: Record<string, unknown[]> = {};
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
  fs.writeFileSync(path.join(__dirname, 'a11y-violations-brand.json'), JSON.stringify(violations, null, 2));
  expect
    .soft(
      results.violations.map((v) => `${v.id} (${v.impact}) x${v.nodes.length}: ${v.nodes[0]?.target}`),
      `axe violations on ${label}`,
    )
    .toEqual([]);
}

test.beforeAll(async ({ browser }) => {
  test.setTimeout(300_000);
  await test.step('Create the admin, accept the invite, sign in once', async () => {
    expect(artisan(['studyfuel:make-admin', admin.email, admin.name])).toContain('Invite sent');
    const link = await waitForInviteLink(admin.email);
    const ctx = await browser.newContext({ baseURL: BASE_URL });
    const p = await ctx.newPage();
    await p.goto(toBase(link));
    await expect(p.getByRole('heading', { name: 'Set your password' })).toBeVisible();
    await p.getByLabel('New password').fill(admin.password);
    await p.getByLabel('Confirm password').fill(admin.password);
    await p.getByRole('button', { name: 'Set password' }).click();
    await expect(p).toHaveURL(/\/admin\/login/);
    // Wait for Livewire to hydrate, otherwise the fill is wiped and the submit is lost.
    await p.waitForLoadState('networkidle');
    const email = p.getByRole('textbox', { name: 'Email address' });
    const pass = p.getByRole('textbox', { name: 'Password' });
    await email.fill(admin.email);
    await pass.fill(admin.password);
    await expect(email).toHaveValue(admin.email);
    await p.getByRole('button', { name: 'Sign in' }).click();
    // The first dashboard render after a cold start can take well over the default timeout.
    await expect(p.getByRole('heading', { level: 1, name: 'Dashboard' })).toBeVisible({ timeout: 120_000 });
    await ctx.storageState({ path: STATE });
    await ctx.close();
  });
});

test('1. login page: AdminFuel wordmark and favicon', async ({ browser }) => {
  const { context, page } = await newPage(browser, 'light', false);
  await test.step('Open the login page', async () => openLogin(page, 'light'));
  await test.step('Logo is the AdminFuel wordmark and renders', async () => {
    const logo = page.locator(`img[src="${WORDMARK.light}"]`);
    await expect(logo).toBeVisible();
    await expect.poll(() => logo.evaluate((i: HTMLImageElement) => i.naturalWidth)).toBeGreaterThan(0);
    await expect(page.locator('img[src*="studyfuel"]')).toHaveCount(0);
  });
  await test.step('Favicon is the AdminFuel mark', async () => {
    await expect(page.locator('link[rel~="icon"]')).toHaveAttribute('href', '/brand/adminfuel-mark.svg');
    await expect(page.locator('link[href*="studyfuel-mark.svg"]')).toHaveCount(0);
    const res = await page.request.get('/brand/adminfuel-mark.svg');
    expect(res.ok()).toBe(true);
  });
  await context.close();
});

test('2. dashboard: topbar logo is the wordmark and fits the topbar', async ({ browser }) => {
  const { context, page } = await newPage(browser, 'light', true);
  await test.step('Open the dashboard', async () => openDashboard(page, 'light'));
  await test.step('Topbar logo is the AdminFuel wordmark', async () => {
    const logo = topbarLogo(page, 'light').first();
    await expect(logo).toBeVisible();
    await expect.poll(() => logo.evaluate((i: HTMLImageElement) => i.naturalWidth)).toBeGreaterThan(0);
  });
  await test.step('Logo is no taller than 2rem + 1px and sits inside the topbar', async () => {
    const m = await page.evaluate((src) => {
      const img = document.querySelector(`.fi-topbar img[src="${src}"]`)!.getBoundingClientRect();
      const bar = document.querySelector('.fi-topbar')!.getBoundingClientRect();
      const rem = parseFloat(getComputedStyle(document.documentElement).fontSize);
      return { h: img.height, w: img.width, top: img.top - bar.top, bottom: bar.bottom - img.bottom, rem };
    }, WORDMARK.light);
    expect(m.w).toBeGreaterThan(0);
    expect(m.h).toBeLessThanOrEqual(2 * m.rem + 1);
    expect(m.top).toBeGreaterThanOrEqual(0);
    expect(m.bottom).toBeGreaterThanOrEqual(0);
  });
  await context.close();
});

for (const mode of MODES) {
  test(`3. login submit button: white text >= 4.5:1 (${mode})`, async ({ browser }) => {
    const { context, page } = await newPage(browser, mode, false);
    await openLogin(page, mode);
    const btn = page.getByRole('button', { name: 'Sign in' });
    const styles = await btn.evaluate((e) => {
      const s = getComputedStyle(e);
      return { bg: s.backgroundColor, fg: s.color };
    });
    const bg = await toRgb(page, styles.bg);
    const fg = await toRgb(page, styles.fg);
    expect(fg, 'button text is white').toEqual([255, 255, 255]);
    const ratio = contrast(fg, bg);
    test.info().annotations.push({ type: 'contrast', description: `${mode}: ${styles.bg} -> ${ratio.toFixed(2)}:1` });
    expect(ratio, `contrast of white on ${styles.bg}`).toBeGreaterThanOrEqual(4.5);
    await context.close();
  });
}

test('3b. primary is teal; danger stays red', async ({ browser }) => {
  const { context, page } = await newPage(browser, 'light', false);
  await openLogin(page, 'light');
  const [p600, p500, d600] = await page.evaluate(() => {
    const v = (n: string) => {
      const el = document.createElement('div');
      el.style.color = `var(${n})`;
      document.body.appendChild(el);
      const c = getComputedStyle(el).color;
      el.remove();
      return c;
    };
    return [v('--primary-600'), v('--primary-500'), v('--danger-600')];
  });
  // Filament serves the shades as rounded oklch(), so allow +-3 per channel against the configured hex.
  const near = (got: number[], want: number[]) => got.forEach((v, i) => expect(Math.abs(v - want[i])).toBeLessThanOrEqual(3));
  near(await toRgb(page, p600), [0x12, 0x6f, 0x73]);
  near(await toRgb(page, p500), [0x14, 0x81, 0x85]);
  const [r, g, b] = await toRgb(page, d600);
  expect(r, 'danger is red').toBeGreaterThan(g * 2);
  expect(r).toBeGreaterThan(b * 2);
  await context.close();
});

for (const mode of MODES) {
  test(`4+5. login and dashboard: axe and screenshots (${mode})`, async ({ browser }) => {
    test.setTimeout(120_000);
    const login = await newPage(browser, mode, false);
    await test.step('Login page: axe', async () => {
      await openLogin(login.page, mode);
      await expect(login.page.locator(`img[src="${WORDMARK[mode]}"]`)).toBeVisible();
      // Filament renders both logos and hides one with `dark:` classes: the other file must be hidden.
      await expect(login.page.locator(`img[src="${WORDMARK[mode === 'light' ? 'dark' : 'light']}"]`)).toBeHidden();
      await axeScan(login.page, `login-${mode}`);
    });
    await test.step('Login page: screenshot', async () => {
      await expect(login.page).toHaveScreenshot(`login-${mode}.png`, { maxDiffPixelRatio: 0.01 });
      // The page tolerance (1% = ~10k px) is bigger than the logo: pin the logo itself, so a wrong-colour file fails.
      await expect(login.page.locator(`img[src="${WORDMARK[mode]}"]`)).toHaveScreenshot(`logo-login-${mode}.png`, { maxDiffPixels: 30 });
    });
    await login.context.close();

    const dash = await newPage(browser, mode, true);
    await test.step('Dashboard: axe', async () => {
      await openDashboard(dash.page, mode);
      await expect(topbarLogo(dash.page, mode).first()).toBeVisible();
      await axeScan(dash.page, `dashboard-${mode}`);
    });
    await test.step('Dashboard: topbar logo screenshot', async () => {
      await expect(topbarLogo(dash.page, mode).first()).toHaveScreenshot(`logo-topbar-${mode}.png`, { maxDiffPixels: 30 });
    });
    await test.step('Dashboard: screenshot (figures and user name masked)', async () => {
      await expect(dash.page).toHaveScreenshot(`dashboard-${mode}.png`, {
        maxDiffPixelRatio: 0.01,
        mask: [dash.page.locator('main'), dash.page.locator('.fi-user-menu')],
      });
    });
    await dash.context.close();
  });
}
