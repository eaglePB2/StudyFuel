/**
 * Feature:  AdminFuel AF-P2 Catalogue (Filament panel at /admin: Shops, Foods, Tags, Reviews, FAQ)
 * Spec:     docs/admin/af-p2-catalogue.md (Panel screens, Moderation mail, API, Tests > Playwright)
 * Written:  2026-12-07
 * Dev URL:  ADMIN_BASE_URL (AF-P2 stack: http://localhost:8102), Mailpit API MAILPIT_URL (http://localhost:8125)
 *
 * Scenarios
 *   1. Hide a food with a reason and "Also email the partner" ticked: the mail reaches Mailpit with the
 *      reason and without the admin's name or email; Restore sends the "visible again" mail.
 *   2. Merge two tags: the source disappears, the foods keep a link to the target, no duplicate links.
 *   3. Add an FAQ category and entry: GET /api/v1/faq lists it; unpublishing removes it.
 *   4. Hide a review: the food's rating changes in the Foods table and View modal; Unhide restores it.
 *   6. axe (wcag2a/aa, 2.1 a/aa) on Shops, Foods, Tags, Reviews, FAQ entries, FAQ categories, a shop and a
 *      food View modal, the food Hide modal and the tag Merge modal, in light AND dark mode. Violations are
 *      written to a11y-violations-p2.json and fail the test visibly (soft assertions; only Filament's Filter-button rule is disabled, see FILAMENT_AXE_DISABLED).
 *   5. Foods table at 390px: screenshot and no horizontal page overflow.
 *
 * Preconditions: the AF-P2 compose stack is running, migrated, with the queue worker and Mailpit.
 * Fixtures are created with the product's own factories through tinker (a partner with a verified account,
 * two foods, two tags, two students with ratings) and removed in afterAll. All names carry a per-run suffix, so
 * the spec can be re-run without cleaning the db. The admin is made with `studyfuel:make-admin` and accepts the
 * emailed invite, like AF-P1 (no fixed passwords).
 *
 * Run (from e2e/admin) against the AF-P2 stack:
 *   ADMIN_BASE_URL=http://localhost:8102 MAILPIT_URL=http://localhost:8125 COMPOSE_PROJECT=af2 \
 *   COMPOSE_ENV_FILE=<path to the stack's env file> npx playwright test af-p2-catalogue.spec.ts
 */
import AxeBuilder from '@axe-core/playwright';
import { expect, test, type Browser, type Locator, type Page } from '@playwright/test';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { artisan, BASE_URL, randomPassword, toBase, waitForInviteLink } from './helpers';

const MAILPIT = process.env.MAILPIT_URL ?? 'http://localhost:8125';
const RUN = `${Date.now().toString(36)}${Math.random().toString(36).slice(2, 5)}`;
const SCREENS = path.join(__dirname, 'screens');
const STATE_DIR = fs.mkdtempSync(path.join(os.tmpdir(), 'af2-e2e-'));
const STATE = path.join(STATE_DIR, 'super.json');

const admin = { email: `e2e.super.${RUN}@e2e.test`, name: `E2E Super ${RUN}`, password: randomPassword() };
const partnerEmail = `e2e.p2partner.${RUN}@e2e.test`;
const names = {
  shop: `E2E Shop ${RUN}`,
  food1: `E2E Noodles ${RUN}`,
  food2: `E2E Rice ${RUN}`,
  tagSrc: `e2e src ${RUN}`.toLowerCase(),
  tagDst: `e2e dst ${RUN}`.toLowerCase(),
  catName: `E2E Category ${RUN}`,
  question: `E2E question ${RUN}?`,
  answer: `E2E answer ${RUN}.`,
};
const reviews = { high: `E2E great review ${RUN}`, low: `E2E meh review ${RUN}` };

/** Run PHP in the app container through tinker; the code prints one `FX{json}` line. */
function tinker<T = unknown>(php: string): T {
  const b64 = Buffer.from(php).toString('base64');
  const out = artisan(['tinker', `--execute=eval(base64_decode('${b64}'));`]);
  const m = out.match(/FX(\{.*\}|\[.*\])/);
  if (!m) throw new Error(`tinker printed no FX line: ${out.slice(0, 500)}`);
  return JSON.parse(m[1]) as T;
}

interface Fixture {
  food1: number;
  food2: number;
  tagSrc: number;
  tagDst: number;
  merchant: number;
}
let fx: Fixture;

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
  });
  if (opts.dark) await context.addInitScript(() => localStorage.setItem('filament:theme:mode', 'dark'));
  return { context, page: await context.newPage() };
}

/** Filters the table and waits until Livewire applied it (header row + exactly one match). */
async function searchTable(page: Page, text: string) {
  await page.getByRole('searchbox', { name: 'Search', exact: true }).fill(text);
  await expect(page.getByRole('table').getByRole('row')).toHaveCount(2);
}

/**
 * The dialog root is a zero-size positioning container (Playwright treats it as hidden), so open/closed is
 * asserted on its submit button.
 */
const modalButton = (modal: Locator) => modal.getByRole('button', { name: /^(Submit|Create|Save|Save changes)$/ });

const row = (page: Page, text: string) => page.getByRole('row').filter({ hasText: text });

async function openScreen(page: Page, url: string, heading: string) {
  await page.goto(url);
  await expect(page.getByRole('heading', { level: 1, name: heading })).toBeVisible();
  await expect(page.getByRole('table').first()).toBeVisible();
}

/** Fills the open modal (reason optional), ticks the email box if asked, submits, waits for it to close. */
async function submitModal(page: Page, opts: { reason?: string; email?: boolean }) {
  const modal = page.getByRole('dialog');
  await expect(modalButton(modal)).toBeVisible();
  if (opts.reason !== undefined) await modal.getByRole('textbox', { name: 'Reason' }).fill(opts.reason);
  if (opts.email) await modal.getByRole('checkbox', { name: 'Also email the partner' }).check();
  await modal.getByRole('button', { name: 'Submit' }).click();
  await expect(modalButton(modal)).toBeHidden();
}

interface MailMessage {
  Subject: string;
  Text: string;
  HTML: string;
}

/** Polls Mailpit for a mail to `to` whose subject matches; returns it (full body). */
async function waitForMail(to: string, subject: RegExp): Promise<MailMessage> {
  const deadline = Date.now() + 100_000;
  while (Date.now() < deadline) {
    const res = await fetch(`${MAILPIT}/api/v1/search?query=${encodeURIComponent(`to:${to}`)}`);
    const body = (await res.json()) as { messages: { ID: string; Subject: string }[] };
    for (const m of body.messages ?? []) {
      if (!subject.test(m.Subject)) continue;
      return (await (await fetch(`${MAILPIT}/api/v1/message/${m.ID}`)).json()) as MailMessage;
    }
    await new Promise((r) => setTimeout(r, 1000));
  }
  throw new Error(`No mail to ${to} matching ${subject} within 100s`);
}

async function mailCount(to: string): Promise<number> {
  const res = await fetch(`${MAILPIT}/api/v1/search?query=${encodeURIComponent(`to:${to}`)}`);
  return ((await res.json()) as { messages: unknown[] }).messages?.length ?? 0;
}

const violations: Record<string, unknown[]> = {};

/*
 * Documented axe exception (same as AF-P1, Filament internals, not fixable in app code): label-content-name-mismatch.
 * The table "Filter" icon button has aria-label="Filter" but also renders the active-filter count badge as visible
 * text, so the visible text is not part of the accessible name. Every scanned page has a table (modals sit on top
 * of one), so this single rule is disabled in axeScan; no other rule is.
 */
const FILAMENT_AXE_DISABLED = ['label-content-name-mismatch'];

/** Strict axe scan: every violation (any impact) fails the test; all are written to a11y-violations-p2.json. */
async function axeScan(page: Page, label: string) {
  const results = await new AxeBuilder({ page })
    .withTags(['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa'])
    .disableRules(FILAMENT_AXE_DISABLED)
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
  fs.writeFileSync(path.join(__dirname, 'a11y-violations-p2.json'), JSON.stringify(violations, null, 2));
  expect
    .soft(
      results.violations.map((v) => `${v.id} (${v.impact}) x${v.nodes.length}: ${v.nodes[0]?.target}`),
      `axe violations on ${label}`,
    )
    .toEqual([]);
}

test.describe.configure({ mode: 'serial' });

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
    await expect(loginPage).toHaveURL(/\/admin(\/partners)?\/?$/); // the login heading also matches h1, so wait for the redirect
    await c2.storageState({ path: STATE });
    await c2.close();
  });

  await test.step('Create the shop, foods, tags and two reviews with the product factories', async () => {
    fx = tinker<Fixture>(String.raw`
      $m = \App\Models\Merchant::factory()->create(['name'=>'${names.shop}']);
      $m->user->forceFill(['email'=>'${partnerEmail}','name'=>'E2E Partner ${RUN}','email_verified_at'=>now()])->save();
      $f1 = \App\Models\Food::factory()->create(['merchant_id'=>$m->id,'name'=>'${names.food1}']);
      $f2 = \App\Models\Food::factory()->create(['merchant_id'=>$m->id,'name'=>'${names.food2}']);
      $a = \App\Models\Tag::factory()->named('${names.tagSrc}')->create();
      $b = \App\Models\Tag::factory()->named('${names.tagDst}')->create();
      $f1->tags()->attach([$a->id, $b->id]); // overlap: both tags on food 1 (merge must not duplicate the link)
      $f2->tags()->attach([$a->id]);
      foreach ([[5,'${reviews.high}'],[3,'${reviews.low}']] as $i => [$stars,$comment]) {
        $u = \App\Models\User::factory()->create(['name'=>"Reviewer$i Tester ${RUN}"]);
        $o = \App\Models\Order::factory()->create(['user_id'=>$u->id,'merchant_id'=>$m->id]);
        $it = \App\Models\OrderItem::factory()->create(['order_id'=>$o->id,'food_id'=>$f1->id]);
        \App\Models\FoodRating::factory()->forItem($it)->create(['stars'=>$stars,'comment'=>$comment]);
      }
      $f1->refreshRating();
      echo 'FX'.json_encode(['food1'=>$f1->id,'food2'=>$f2->id,'tagSrc'=>$a->id,'tagDst'=>$b->id,'merchant'=>$m->id]);
    `);
  });
});

test.afterAll(() => {
  fs.rmSync(STATE_DIR, { recursive: true, force: true });
  try {
    // Best-effort cleanup of this run's data (FAQ rows and fixtures); never fails the run.
    tinker(String.raw`
      try {
        $c = \App\Models\FaqCategory::where('name','${names.catName}')->first();
        if ($c) { \App\Models\FaqEntry::where('faq_category_id',$c->id)->delete(); $c->delete(); }
        \App\Models\Tag::whereIn('name',['${names.tagSrc}','${names.tagDst}'])->each(fn($t) => $t->foods()->detach());
        \App\Models\Tag::whereIn('name',['${names.tagSrc}','${names.tagDst}'])->delete();
        $m = \App\Models\Merchant::where('name','${names.shop}')->first();
        if ($m) {
          $ids = \App\Models\Food::withTrashed()->where('merchant_id',$m->id)->pluck('id');
          \App\Models\FoodRating::whereIn('food_id',$ids)->delete();
          \App\Models\OrderItem::whereIn('food_id',$ids)->delete();
          \App\Models\Order::where('merchant_id',$m->id)->delete();
          \App\Models\Food::withTrashed()->whereIn('id',$ids)->forceDelete();
          $u = $m->user; $m->delete(); $u->delete();
        }
        \App\Models\User::where('name','like','Reviewer% Tester ${RUN}')->delete();
      } catch (\Throwable $e) {}
      echo 'FX{}';
    `);
  } catch {
    /* leftovers carry the run suffix and are harmless */
  }
});

test('1. hide a food with a reason and email the partner, then restore it', async ({ browser }) => {
  test.setTimeout(240_000);
  const { context, page } = await asAdmin(browser);
  const reason = `Photo breaks the house rules ${RUN}`;

  await test.step('Open Foods from the Catalogue navigation and find the food', async () => {
    await page.goto('/admin');
    await page.getByRole('navigation', { name: 'Sidebar navigation' }).getByRole('link', { name: 'Foods' }).click();
    await expect(page.getByRole('heading', { level: 1, name: 'Foods' })).toBeVisible();
    await searchTable(page, names.food1);
    await expect(row(page, names.food1).getByText('Visible', { exact: true })).toBeVisible();
  });

  await test.step('Hide needs a reason of at least 5 characters', async () => {
    await row(page, names.food1).getByRole('button', { name: 'Hide' }).click();
    const modal = page.getByRole('dialog');
    await expect(modal.getByRole('heading', { name: 'Hide' })).toBeVisible();
    await expect(modal.getByRole('checkbox', { name: 'Also email the partner' })).not.toBeChecked();
    await page.screenshot({ path: path.join(SCREENS, 'food-hide-modal.png') });
    await modal.getByRole('textbox', { name: 'Reason' }).fill('no');
    await modal.getByRole('button', { name: 'Submit' }).click();
    await expect(modalButton(modal)).toBeVisible(); // validation kept the modal open
    await expect(row(page, names.food1).getByText('Hidden by admin')).toHaveCount(0);
  });

  await test.step('Hide with a valid reason and "Also email the partner" ticked', async () => {
    const modal = page.getByRole('dialog');
    await modal.getByRole('textbox', { name: 'Reason' }).fill(reason);
    await modal.getByRole('checkbox', { name: 'Also email the partner' }).check();
    await modal.getByRole('button', { name: 'Submit' }).click();
    await expect(modalButton(modal)).toBeHidden();
    await expect(row(page, names.food1).getByText('Hidden by admin')).toBeVisible();
    await expect(row(page, names.food1).getByRole('button', { name: 'Restore' })).toBeVisible();
    await page.screenshot({ path: path.join(SCREENS, 'foods-list.png') });
  });

  await test.step('The hide mail is in Mailpit with the reason and without the admin', async () => {
    const mail = await waitForMail(partnerEmail, /hidden on StudyFuel/i);
    const text = `${mail.Text}\n${mail.HTML}`;
    expect(text).toContain(names.food1);
    expect(text).toContain(reason);
    expect(text).toContain('Contact the StudyFuel team if you think this is a mistake');
    expect(text).not.toContain(admin.name);
    expect(text).not.toContain(admin.email);
  });

  await test.step('Restore and hide again without the email box: no extra mail', async () => {
    const before = await mailCount(partnerEmail);
    await row(page, names.food1).getByRole('button', { name: 'Restore' }).click();
    await submitModal(page, { email: false });
    await expect(row(page, names.food1).getByText('Visible', { exact: true })).toBeVisible();
    await row(page, names.food1).getByRole('button', { name: 'Hide' }).click();
    await submitModal(page, { reason: `Second hide ${RUN}`, email: false });
    await expect(row(page, names.food1).getByText('Hidden by admin')).toBeVisible();
    await expect.poll(() => mailCount(partnerEmail), { timeout: 5_000 }).toBe(before);
  });

  await test.step('Restore with the email ticked: the "visible again" mail arrives', async () => {
    await row(page, names.food1).getByRole('button', { name: 'Restore' }).click();
    await submitModal(page, { email: true });
    await expect(row(page, names.food1).getByText('Visible', { exact: true })).toBeVisible();
    const mail = await waitForMail(partnerEmail, /visible again on StudyFuel/i);
    const text = `${mail.Text}\n${mail.HTML}`;
    expect(text).toContain(names.food1);
    expect(text).not.toContain(admin.email);
    expect(text).not.toContain(admin.name);
  });

  await test.step('The audit log has food.hidden and food.restored for the food', async () => {
    await page.goto('/admin/audit-log');
    await expect(page.getByRole('heading', { level: 1, name: 'Audit log' })).toBeVisible();
    await expect(page.getByRole('row').filter({ hasText: 'food.hidden' }).filter({ hasText: names.food1 }).first()).toBeVisible();
    await expect(page.getByRole('row').filter({ hasText: 'food.restored' }).filter({ hasText: names.food1 }).first()).toBeVisible();
  });

  await context.close();
});

test('2. merge two tags: source disappears, foods keep the target, no duplicates', async ({ browser }) => {
  const { context, page } = await asAdmin(browser);

  await test.step('Both tags are listed with their food counts', async () => {
    await openScreen(page, '/admin/tags', 'Tags');
    await searchTable(page, names.tagSrc);
    await expect(row(page, names.tagSrc)).toContainText('2'); // food 1 + food 2
    await page.screenshot({ path: path.join(SCREENS, 'tags-list.png') });
    await searchTable(page, names.tagDst);
    await expect(row(page, names.tagDst)).toContainText('1'); // food 1 only
  });

  await test.step('Merge the source into the target', async () => {
    await searchTable(page, names.tagSrc);
    await row(page, names.tagSrc).getByRole('button', { name: 'Merge into' }).click();
    const modal = page.getByRole('dialog');
    await expect(modalButton(modal)).toBeVisible();
    await page.screenshot({ path: path.join(SCREENS, 'tag-merge-modal.png') });
    await modal.getByRole('button', { name: 'Merge into' }).click();
    await page.getByRole('option', { name: names.tagDst }).click();
    await modal.getByRole('button', { name: 'Submit' }).click();
    await expect(modalButton(modal)).toBeHidden();
    await expect(page.getByText(/Merged, \d+ foods? moved/)).toBeVisible();
  });

  await test.step('The source tag is gone; the target now counts both foods', async () => {
    await page.goto('/admin/tags');
    await page.getByRole('searchbox', { name: 'Search', exact: true }).fill(names.tagSrc);
    await expect(row(page, names.tagSrc)).toHaveCount(0);
    await searchTable(page, names.tagDst);
    await expect(row(page, names.tagDst)).toContainText('2');
  });

  await test.step('Each food has exactly one link to the target and none to the source', async () => {
    const out = tinker<{ src: number; dstFood1: number; dstFood2: number }>(String.raw`
      echo 'FX'.json_encode([
        'src' => \App\Models\Tag::where('name','${names.tagSrc}')->count(),
        'dstFood1' => \DB::table('food_tag')->where('tag_id',${fx.tagDst})->where('food_id',${fx.food1})->count(),
        'dstFood2' => \DB::table('food_tag')->where('tag_id',${fx.tagDst})->where('food_id',${fx.food2})->count(),
      ]);
    `);
    expect(out).toEqual({ src: 0, dstFood1: 1, dstFood2: 1 });
  });

  await test.step('The merge is audited', async () => {
    await page.goto('/admin/audit-log');
    await expect(page.getByRole('heading', { level: 1, name: 'Audit log' })).toBeVisible();
    await expect(page.getByRole('row').filter({ hasText: 'tag.merged' }).first()).toBeVisible();
  });

  await context.close();
});

test('3. FAQ entry appears in the public API and disappears when unpublished', async ({ browser, request }) => {
  test.setTimeout(240_000);
  const { context, page } = await asAdmin(browser);
  const faq = async () =>
    (await (await request.get(`${BASE_URL}/api/v1/faq`)).json()) as {
      data: { name: string; entries: { question: string; answer: string }[] }[];
    };

  await test.step('The new category is not in the API yet', async () => {
    expect(JSON.stringify(await faq())).not.toContain(names.catName);
  });

  await test.step('Create an FAQ category', async () => {
    await openScreen(page, '/admin/faq-categories', 'FAQ categories');
    await page.getByRole('button', { name: /New FAQ category|Create/ }).first().click();
    const modal = page.getByRole('dialog');
    await modal.getByRole('textbox', { name: 'Name' }).fill(names.catName);
    await page.screenshot({ path: path.join(SCREENS, 'faq-category-create.png') });
    await modal.getByRole('button', { name: 'Create', exact: true }).click();
    await expect(modalButton(modal)).toBeHidden();
    await expect(row(page, names.catName)).toBeVisible();
  });

  await test.step('Create an FAQ entry in that category', async () => {
    await openScreen(page, '/admin/faq-entries', 'FAQ');
    await page.getByRole('button', { name: /New FAQ entry|Create/ }).first().click();
    const modal = page.getByRole('dialog');
    await expect(modalButton(modal)).toBeVisible();
    await modal.getByRole('combobox', { name: 'Category' }).selectOption({ label: names.catName });
    await modal.getByRole('textbox', { name: 'Question' }).fill(names.question);
    await modal.getByRole('textbox', { name: 'Answer' }).fill(names.answer);
    await page.screenshot({ path: path.join(SCREENS, 'faq-entry-create.png') });
    await modal.getByRole('button', { name: 'Create', exact: true }).click();
    await expect(modalButton(modal)).toBeHidden();
    await searchTable(page, names.question);
    await expect(row(page, names.question)).toContainText(names.catName);
  });

  await test.step('GET /api/v1/faq lists the category, question and answer', async () => {
    const res = await request.get(`${BASE_URL}/api/v1/faq`);
    expect(res.status()).toBe(200);
    expect(res.headers()['cache-control']).toContain('max-age=300');
    const cat = (await faq()).data.find((c) => c.name === names.catName);
    expect(cat?.entries).toEqual([expect.objectContaining({ question: names.question, answer: names.answer })]);
  });

  await test.step('Unpublish the entry (edit, switch off Published)', async () => {
    await row(page, names.question).getByRole('button', { name: 'Edit' }).click();
    const modal = page.getByRole('dialog');
    await expect(modalButton(modal)).toBeVisible();
    await modal.getByRole('switch', { name: 'Published' }).click();
    await modalButton(modal).click();
    await expect(modalButton(modal)).toBeHidden();
  });

  await test.step('The unpublished entry (and its now-empty category) is gone from the API', async () => {
    await expect.poll(async () => JSON.stringify(await faq())).not.toContain(names.question);
    expect(JSON.stringify(await faq())).not.toContain(names.catName);
  });

  await test.step('The audit log has faq.created and faq.updated', async () => {
    await page.goto('/admin/audit-log');
    await expect(page.getByRole('heading', { level: 1, name: 'Audit log' })).toBeVisible();
    await expect(page.getByRole('row').filter({ hasText: 'faq.created' }).first()).toBeVisible();
    await expect(page.getByRole('row').filter({ hasText: 'faq.updated' }).first()).toBeVisible();
  });

  await context.close();
});

test('4. hiding a review changes the food rating; unhide restores it', async ({ browser }) => {
  test.setTimeout(240_000);
  const { context, page } = await asAdmin(browser);

  await test.step('Foods table starts at two reviews averaging 4', async () => {
    await openScreen(page, '/admin/foods', 'Foods');
    await searchTable(page, names.food1);
    await expect(row(page, names.food1)).toContainText(/\b4(\.0+)? \(2\)/);
  });

  await test.step('Find the 3-star review in Reviews and hide it', async () => {
    await openScreen(page, '/admin/reviews', 'Reviews');
    await searchTable(page, reviews.low);
    await expect(row(page, reviews.low)).toContainText('3 of 5');
    await expect(row(page, reviews.low)).toContainText(`Reviewer1 ${RUN[0].toUpperCase()}.`); // reviewerName(), never the email
    await expect(row(page, reviews.low)).not.toContainText('@');
    await page.screenshot({ path: path.join(SCREENS, 'reviews-list.png') });
    await row(page, reviews.low).getByRole('button', { name: 'Hide' }).click();
    await submitModal(page, { reason: `Abusive wording ${RUN}`, email: false });
    await expect(row(page, reviews.low).getByText('Hidden', { exact: true })).toBeVisible();
    await expect(row(page, reviews.low).getByRole('button', { name: 'Unhide' })).toBeVisible();
  });

  await test.step('Foods table now shows one review averaging 5', async () => {
    await openScreen(page, '/admin/foods', 'Foods');
    await searchTable(page, names.food1);
    await expect(row(page, names.food1)).toContainText(/\b5(\.0+)? \(1\)/);
    await row(page, names.food1).getByRole('button', { name: 'View' }).click();
    const modal = page.getByRole('dialog');
    await expect(modal.getByRole('region', { name: 'Food' })).toContainText(/Rating\s*5(\.0+)? \(1\)/);
    await expect(modal.getByRole('region', { name: 'Newest reviews' })).toContainText(`${reviews.low} (hidden)`);
    await page.keyboard.press('Escape');
    await expect(modal.getByRole('region', { name: 'Food' })).toBeHidden();
  });

  await test.step('Unhide: the rating goes back to 4 with two reviews', async () => {
    await openScreen(page, '/admin/reviews', 'Reviews');
    await searchTable(page, reviews.low);
    await row(page, reviews.low).getByRole('button', { name: 'Unhide' }).click();
    await submitModal(page, { email: false });
    await expect(row(page, reviews.low).getByText('Visible', { exact: true })).toBeVisible();
    await openScreen(page, '/admin/foods', 'Foods');
    await searchTable(page, names.food1);
    await expect(row(page, names.food1)).toContainText(/\b4(\.0+)? \(2\)/);
  });

  await context.close();
});

test('5. Foods table at 390px: screenshot, no horizontal page overflow', async ({ browser }) => {
  const { context, page } = await asAdmin(browser, { width: 390, height: 844 });
  await openScreen(page, '/admin/foods', 'Foods');
  const overflow = await page.evaluate(() => document.documentElement.scrollWidth - document.documentElement.clientWidth);
  expect(overflow).toBeLessThanOrEqual(0);
  await page.screenshot({ path: path.join(SCREENS, 'foods-list-mobile-390x844.png') });
  await context.close();
});

const SCREENS_TO_SCAN = [
  { label: 'shops', url: '/admin/shops', heading: 'Shops' },
  { label: 'foods', url: '/admin/foods', heading: 'Foods' },
  { label: 'tags', url: '/admin/tags', heading: 'Tags' },
  { label: 'reviews', url: '/admin/reviews', heading: 'Reviews' },
  { label: 'faq-entries', url: '/admin/faq-entries', heading: 'FAQ' },
  { label: 'faq-categories', url: '/admin/faq-categories', heading: 'FAQ categories' },
];

test('6. axe: no violations on every Catalogue screen and modal, light and dark', async ({ browser }) => {
  test.setTimeout(600_000);
  for (const dark of [false, true]) {
    const theme = dark ? 'dark' : 'light';
    const { context, page } = await asAdmin(browser, { dark });
    const themed = async () => {
      if (dark) await expect(page.locator('html')).toHaveClass(/dark/);
    };

    for (const s of SCREENS_TO_SCAN) {
      await test.step(`${s.heading} (${theme})`, async () => {
        await openScreen(page, s.url, s.heading);
        await themed();
        if (!dark) await page.screenshot({ path: path.join(SCREENS, `${s.label}-list.png`) });
        await axeScan(page, `${s.label}-${theme}`);
      });
    }

    await test.step(`Shops: View modal (${theme})`, async () => {
      await openScreen(page, '/admin/shops', 'Shops');
      await searchTable(page, names.shop);
      await row(page, names.shop).getByRole('button', { name: 'View' }).click();
      await expect(page.getByRole('dialog').getByText(names.shop).first()).toBeVisible();
      await axeScan(page, `shop-view-modal-${theme}`);
    });

    await test.step(`Foods: View modal (${theme})`, async () => {
      await openScreen(page, '/admin/foods', 'Foods');
      await searchTable(page, names.food2);
      await row(page, names.food2).getByRole('button', { name: 'View' }).click();
      await expect(page.getByRole('dialog').getByText('Newest reviews')).toBeVisible();
      if (!dark) await page.screenshot({ path: path.join(SCREENS, 'food-view-modal.png') });
      await axeScan(page, `food-view-modal-${theme}`);
    });

    await test.step(`Foods: Hide action modal (${theme})`, async () => {
      await openScreen(page, '/admin/foods', 'Foods');
      await searchTable(page, names.food2);
      await row(page, names.food2).getByRole('button', { name: 'Hide' }).click();
      await expect(page.getByRole('dialog').getByRole('textbox', { name: 'Reason' })).toBeVisible();
      await axeScan(page, `food-hide-modal-${theme}`);
    });

    await test.step(`Tags: Merge action modal (${theme})`, async () => {
      await openScreen(page, '/admin/tags', 'Tags');
      await searchTable(page, names.tagDst);
      await row(page, names.tagDst).getByRole('button', { name: 'Merge into' }).click();
      await expect(modalButton(page.getByRole('dialog'))).toBeVisible();
      await axeScan(page, `tag-merge-modal-${theme}`);
    });

    await context.close();
  }
});
