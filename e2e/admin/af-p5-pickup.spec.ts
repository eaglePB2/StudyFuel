/**
 * Feature:  AdminFuel AF-P5 Pickup (Filament /admin Orders: Pickup column, order view entry, CSV "Pickup at", sort)
 * Contract: docs/api/pickup-slots-v1.md, section "Admin"
 * Written:  2026-12-15
 * Dev URL:  ADMIN_BASE_URL (p7 stack: http://localhost:8109)
 *
 * Scenarios
 *   1. Orders table: "Pickup" column shows the campus-time slot ("d M H:i") for a slotted order and "ASAP" for an ASAP one.
 *   2. Order view: "Pickup" entry shows the same text for both orders.
 *   3. Orders CSV: "Pickup at" header right after "Paid at"; slot time for the slotted order, empty cell for the ASAP one.
 *   4. Sorting by Pickup: ascending lists a real time first, descending lists ASAP first (Postgres nulls-first on desc).
 *
 * Preconditions: compose project p7 running and migrated; Kopi Corner (demo) exists (BrowseDemoSeeder) with the demo
 * student from PickupSlotsDemoSeeder. Per run, the spec creates one slotted and one ASAP paid order via tinker (fictional
 * data, slot = tomorrow 12:30 campus time + a per-run minute offset) and one admin via studyfuel:make-admin + Mailpit invite.
 *
 * Run (from e2e/admin):
 *   ADMIN_BASE_URL=http://localhost:8109 MAILPIT_URL=http://localhost:8133 COMPOSE_PROJECT=p7 \
 *   APP_PORT=8109 DB_PORT=5449 MAILPIT_UI_PORT=8133 ADMINER_PORT=8134 \
 *   E2E_EXPECT_TIMEOUT=30000 E2E_TEST_TIMEOUT=180000 npx playwright test af-p5-pickup.spec.ts --headed
 */
import { expect, test as base, type Page } from '@playwright/test';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { artisan, BASE_URL, randomPassword, toBase, waitForInviteLink } from './helpers';

const RUN = `${Date.now().toString(36)}${Math.random().toString(36).slice(2, 5)}`;
const STATE_DIR = fs.mkdtempSync(path.join(os.tmpdir(), 'af5-e2e-'));
const STATE = path.join(STATE_DIR, 'admin.json');
const admin = { email: `e2e.pickup.${RUN}@e2e.test`, name: `E2E Pickup Admin ${RUN}`, password: randomPassword() };
const CAMPUS_TZ = 'Asia/Kuala_Lumpur'; // config studyfuel.timezone default (UTC+8, no DST)

const nav = (page: Page) => page.getByRole('navigation', { name: 'Sidebar navigation' });
const row = (page: Page, text: string) => page.getByRole('row').filter({ hasText: text });

let slotCode = '';
let asapCode = '';
let slotUtc: Date;
// expected renderings of the slot in campus time
let tableText = '';
let csvText = '';

function campusParts(d: Date) {
  const f = new Intl.DateTimeFormat('en-GB', {
    timeZone: CAMPUS_TZ, day: '2-digit', month: 'short', year: 'numeric', hour: '2-digit', minute: '2-digit',
    hourCycle: 'h23',
  });
  const p = Object.fromEntries(f.formatToParts(d).map((x) => [x.type, x.value]));
  const mon = String(new Date(`${p.month} 1, 2000`).getMonth() + 1).padStart(2, '0');
  return { table: `${p.day} ${p.month} ${p.hour}:${p.minute}`, csv: `${p.year}-${mon}-${p.day} ${p.hour}:${p.minute}` };
}

/** Creates a paid order at the demo shop through tinker; pickup is an ISO UTC string or null (ASAP). Returns its code. */
function makeOrder(pickupIso: string | null): string {
  const pickup = pickupIso ? `\\Carbon\\Carbon::parse('${pickupIso}')` : 'null';
  const php = String.raw`
$shop = \App\Models\Merchant::where('name','Kopi Corner (demo)')->firstOrFail();
$food = $shop->foods()->where('is_active', true)->orderBy('id')->firstOrFail();
$u = \App\Models\User::where('email','slots-demo-student@studyfuel.test')->firstOrFail();
$now = now();
$o = \App\Models\Order::create(['code'=>\App\Support\OrderCode::unique(),'user_id'=>$u->id,'merchant_id'=>$shop->id,'status'=>\App\Enums\OrderStatus::Paid,'total_sen'=>$food->price_sen,'expires_at'=>$now->copy()->addMinutes(30),'paid_at'=>$now,'pickup_at'=>${pickup},'pickup_token'=>\App\Models\Order::newPickupToken()]);
$o->items()->create(['food_id'=>$food->id,'name'=>$food->name,'unit_price_sen'=>$food->price_sen,'quantity'=>1,'line_total_sen'=>$food->price_sen]);
echo 'CODE='.$o->code;`;
  const b64 = Buffer.from(php).toString('base64');
  const out = artisan(['tinker', `--execute=eval(base64_decode('${b64}'));`]);
  const code = out.match(/CODE=(SF-[A-Z0-9]+)/)?.[1];
  if (!code) throw new Error(`tinker printed no order code: ${out}`);
  return code;
}

async function signIn(page: Page, email: string, password: string) {
  for (let attempt = 0; attempt < 3; attempt++) {
    await page.goto('/admin/login');
    await page.getByRole('textbox', { name: 'Email address' }).fill(email);
    await page.getByRole('textbox', { name: 'Password' }).fill(password);
    await page.getByRole('button', { name: 'Sign in' }).click();
    const throttled = page.getByText(/too many login attempts/i);
    await expect(throttled.or(page.locator('body:not(:has(h1:text-is("Sign in")))')).first()).toBeAttached();
    if (await throttled.isVisible()) {
      const secs = Number((await throttled.first().innerText()).match(/(\d+)\s*second/)?.[1] ?? 60);
      await page.waitForTimeout((secs + 1) * 1000); // Filament's login throttle is wall-clock time
      continue;
    }
    return;
  }
}

async function openOrders(page: Page) {
  await page.goto('/admin');
  await nav(page).getByRole('link', { name: 'Orders' }).click();
  await expect(page.getByRole('heading', { level: 1, name: 'Orders' })).toBeVisible();
  await expect(page.getByRole('table').first()).toBeVisible();
}

async function searchTable(page: Page, text: string) {
  await page.getByRole('searchbox', { name: 'Search', exact: true }).fill(text);
  await expect(page.getByRole('table').getByRole('row')).toHaveCount(2);
}

// Signed-in admin page; the state file only exists after beforeAll, so beforeAll itself uses plain contexts.
const test = base.extend<{ adminPage: Page }>({
  adminPage: async ({ browser }, use) => {
    const context = await browser.newContext({ baseURL: BASE_URL, storageState: STATE, acceptDownloads: true, viewport: { width: 1280, height: 800 } });
    await use(await context.newPage());
    await context.close();
  },
});

test.beforeAll(async ({ browser }) => {
  test.setTimeout(300_000);
  await test.step('Create one slotted and one ASAP paid order', async () => {
    // Tomorrow 12:30 campus time (UTC+8 => 04:30 UTC), plus a per-run minute offset (0-14) to keep runs distinguishable.
    const d = new Date();
    d.setUTCDate(d.getUTCDate() + 1);
    d.setUTCHours(4, 30, 0, 0);
    d.setUTCMinutes(30 + (Date.now() % 15));
    slotUtc = d;
    const p = campusParts(slotUtc);
    tableText = p.table;
    csvText = p.csv;
    slotCode = makeOrder(slotUtc.toISOString());
    asapCode = makeOrder(null);
  });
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


test('1. Orders table shows the slot time and ASAP in the Pickup column', async ({ adminPage: page }) => {
  await test.step('Open Orders', async () => {
    await openOrders(page);
    await expect(page.getByRole('columnheader', { name: 'Pickup' })).toBeVisible();
  });
  await test.step('The slotted order shows its campus-time slot', async () => {
    await searchTable(page, slotCode);
    await expect(row(page, slotCode)).toContainText(tableText);
    await expect(row(page, slotCode)).not.toContainText('ASAP');
  });
  await test.step('The ASAP order shows ASAP', async () => {
    await searchTable(page, asapCode);
    await expect(row(page, asapCode).getByText('ASAP', { exact: true })).toBeVisible();
  });
});

test('2. Order view has a Pickup entry', async ({ adminPage: page }) => {
  for (const [code, expected] of [
    [slotCode, tableText],
    [asapCode, 'ASAP'],
  ] as const) {
    await test.step(`Open the order view of ${code === slotCode ? 'the slotted' : 'the ASAP'} order`, async () => {
      await openOrders(page);
      await searchTable(page, code);
      await row(page, code).getByRole('link', { name: 'View' }).click();
      await expect(page.getByRole('heading', { level: 1 })).toContainText(code);
      const entry = page.getByText('Pickup', { exact: true }).first();
      await expect(entry).toBeVisible();
      await expect(page.getByText(expected, { exact: true }).first()).toBeVisible();
    });
  }
});

test('3. CSV has "Pickup at" right after "Paid at"', async ({ adminPage: page }) => {
  await openOrders(page);
  const download = page.waitForEvent('download');
  await page.getByRole('button', { name: 'Export CSV' }).click();
  const buf = fs.readFileSync((await (await download).path())!);
  const lines = buf.toString('utf8').replace(/^\uFEFF/, '').trim().split(/\r?\n/);
  const cells = (l: string) => l.match(/("([^"]|"")*"|[^,]*)(,|$)/g)!.map((c) => c.replace(/,$/, '').replace(/^"|"$/g, ''));

  await test.step('Header order: Paid at then Pickup at', async () => {
    const header = cells(lines[0]).slice(0, cells(lines[0]).length);
    const i = header.indexOf('Paid at');
    expect(i).toBeGreaterThan(-1);
    expect(header[i + 1]).toBe('Pickup at');
  });
  await test.step('Slotted order has the slot time, ASAP order an empty cell', async () => {
    const header = cells(lines[0]);
    const col = header.indexOf('Pickup at');
    const slotLine = lines.filter((l) => l.includes(slotCode));
    const asapLine = lines.filter((l) => l.includes(asapCode));
    expect(slotLine).toHaveLength(1);
    expect(asapLine).toHaveLength(1);
    expect(cells(slotLine[0])[col]).toBe(csvText);
    expect(cells(asapLine[0])[col]).toBe('');
  });
});

test('4. Sorting by Pickup', async ({ adminPage: page }) => {
  await openOrders(page);
  const header = page.getByRole('columnheader', { name: 'Pickup' });
  const firstPickup = () => page.getByRole('table').getByRole('row').nth(1);
  const timePattern = /\d{2} [A-Z][a-z]{2} \d{2}:\d{2}/;

  await test.step('Ascending: a real slot time comes first', async () => {
    await header.getByRole('button').click();
    await expect(firstPickup()).toContainText(timePattern);
    await expect(firstPickup()).not.toContainText('ASAP');
  });
  await test.step('Descending: ASAP orders come first', async () => {
    await header.getByRole('button').click();
    await expect(firstPickup()).toContainText('ASAP');
  });
});
