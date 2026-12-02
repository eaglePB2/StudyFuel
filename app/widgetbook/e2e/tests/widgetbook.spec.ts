/**
 * Feature: Studyfuel Widgetbook catalogue (Flutter web build of the design system)
 * Date: 2026-11-28
 * Dev URL: http://localhost:8099 (started by playwright.config.ts webServer,
 *          serving ../build/web; rebuild with `flutter build web --release`)
 *
 * Scenarios:
 *  1. Catalogue loads with no console errors; sidebar shows Foundations,
 *     Components and all 28 Sf* components.
 *  2. First use case of every component opens without console/page errors.
 *  3. Status overview foundation page renders; the five status labels exist.
 *  4. Dark theme and 1.3x text scale apply via URL addons without errors.
 *  5. Screenshots of light / dark / scale 1.3 saved to ../screenshots.
 *
 * Preconditions: no login or seed data. Flutter renders to canvas, so the
 * test enables the accessibility (semantics) tree to use role/text locators.
 * Widgetbook 3.x uses hash routing: /#/?path=<folder>/<component>/<usecase>.
 */
import { expect, test, type Locator, type Page } from '@playwright/test';
import path from 'node:path';

const COMPONENTS = [
  'Sf Button', 'Sf Text Field', 'Sf Search Bar', 'Sf Chip', 'Sf Merchant Card',
  'Sf Food Card', 'Sf Price', 'Sf Quantity Stepper', 'Sf Status Badge',
  'Sf Order Card', 'Sf Qr Panel', 'Sf Rating Input', 'Sf Empty State',
  'Sf Error State', 'Sf Skeleton', 'Sf App Shell', 'Sf Code Input',
  'Sf Inline Banner', 'Sf Form Scaffold', 'Sf Status Pill', 'Sf Rating Badge',
  'Sf Section Header', 'Sf Info Row', 'Sf Hours Table', 'Sf Cart Line',
  'Sf Bottom Action Bar', 'Sf Partner Order Card', 'Sf Result Sheet',
];

type Check = (page: Page) => Locator;

/** First use case path per component, plus a locator proving it rendered
 *  (Flutter exposes the live widget through the semantics tree). */
const FIRST_USE_CASES: Record<string, { path: string; rendered: Check }> = {
  'Sf Button': { path: 'components/sf-button/filled-enabled', rendered: (p) => p.getByRole('button', { name: 'Place order' }) },
  'Sf Text Field': { path: 'components/sf-text-field/label-inside', rendered: (p) => p.getByRole('textbox', { name: /Email/ }) },
  'Sf Search Bar': { path: 'components/sf-search-bar/default', rendered: (p) => p.getByRole('searchbox', { name: 'Search food or stalls' }) },
  'Sf Chip': { path: 'components/sf-chip/unselected', rendered: (p) => p.getByRole('checkbox', { name: 'Sample Rice' }) },
  'Sf Merchant Card': { path: 'components/sf-merchant-card/open', rendered: (p) => p.getByRole('button', { name: /Demo Stall A/ }) },
  'Sf Food Card': { path: 'components/sf-food-card/default', rendered: (p) => p.getByRole('button', { name: /Sample Chicken Rice.*RM 6\.50/ }) },
  'Sf Price': { path: 'components/sf-price/default', rendered: (p) => p.getByText('RM 6.50') },
  'Sf Quantity Stepper': { path: 'components/sf-quantity-stepper/interactive', rendered: (p) => p.getByRole('button', { name: /Increase quantity/ }) },
  'Sf Status Badge': { path: 'components/sf-status-badge/pending', rendered: (p) => p.getByText('Order status: Pending') },
  'Sf Order Card': { path: 'components/sf-order-card/pending', rendered: (p) => p.getByRole('button', { name: /#DEMO-1042 Order status: Pending/ }) },
  'Sf Qr Panel': { path: 'components/sf-qr-panel/default', rendered: (p) => p.getByRole('img', { name: 'Pickup QR code' }) },
  'Sf Rating Input': { path: 'components/sf-rating-input/interactive', rendered: (p) => p.getByRole('button', { name: '5 stars' }) },
  'Sf Empty State': { path: 'components/sf-empty-state/with-action', rendered: (p) => p.getByRole('button', { name: 'Browse stalls' }) },
  'Sf Error State': { path: 'components/sf-error-state/with-retry', rendered: (p) => p.getByRole('button', { name: 'Try again' }) },
  // Skeleton is decorative: no semantics of its own, so the preview group itself is the signal.
  'Sf Skeleton': { path: 'components/sf-skeleton/box', rendered: (p) => p.getByRole('tab', { name: 'Knobs' }) },
  'Sf App Shell': { path: 'components/sf-app-shell/compact', rendered: (p) => p.getByRole('tab', { name: 'Profile' }) },
  'Sf Code Input': { path: 'components/sf-code-input/empty', rendered: (p) => p.getByRole('textbox', { name: /Verification code, 0 of 6 digits/ }) },
  'Sf Inline Banner': { path: 'components/sf-inline-banner/error', rendered: (p) => p.getByText('Wrong email or password. Please try again.') },
  'Sf Form Scaffold': { path: 'components/sf-form-scaffold/default', rendered: (p) => p.getByRole('button', { name: 'Log in' }) },
  'Sf Status Pill': { path: 'components/sf-status-pill/open', rendered: (p) => p.getByText('Open') },
  'Sf Rating Badge': { path: 'components/sf-rating-badge/default', rendered: (p) => p.getByText('rating 4.5 of 5, 12 ratings') },
  'Sf Section Header': { path: 'components/sf-section-header/default', rendered: (p) => p.getByText('Our partners') },
  'Sf Info Row': { path: 'components/sf-info-row/phone', rendered: (p) => p.getByText(/^Phone: \S+/) },
  'Sf Hours Table': { path: 'components/sf-hours-table/with-breaks', rendered: (p) => p.getByText(/Mon/) },
  'Sf Cart Line': { path: 'components/sf-cart-line/interactive', rendered: (p) => p.getByRole('button', { name: 'Remove Sample Chicken Rice' }) },
  'Sf Bottom Action Bar': { path: 'components/sf-bottom-action-bar/add-to-cart', rendered: (p) => p.getByRole('button', { name: 'Add to cart · RM 17.00' }) },
  'Sf Partner Order Card': { path: 'components/sf-partner-order-card/paid', rendered: (p) => p.getByRole('button', { name: 'Start preparing' }) },
  'Sf Result Sheet': { path: 'components/sf-result-sheet/success', rendered: (p) => p.getByRole('button', { name: 'Scan next' }) },
};

const STATUSES = ['Pending', 'Preparing', 'Ready', 'Collected', 'Cancelled'];
const SHOTS = path.join(__dirname, '..', 'screenshots');

/** Collects console errors and uncaught page errors. */
function trackErrors(page: Page): string[] {
  const errors: string[] = [];
  page.on('console', (m) => {
    if (m.type() === 'error') errors.push(`console: ${m.text()}`);
  });
  page.on('pageerror', (e) => errors.push(`pageerror: ${e.message}`));
  return errors;
}

/** Opens a Widgetbook URL, waits for first Flutter frame, enables semantics. */
async function openCatalogue(page: Page, query: string) {
  await page.goto(`/#/?${query}`);
  const placeholder = page.locator('flt-semantics-placeholder');
  await placeholder.waitFor({ state: 'attached', timeout: 90_000 });
  await placeholder.evaluate((el) => (el as HTMLElement).click());
  await expect(page.locator('flt-semantics').first()).toBeAttached();
}

test('catalogue loads and sidebar lists every component', async ({ page }) => {
  const errors = trackErrors(page);

  await test.step('Open the catalogue and enable accessibility', async () => {
    await openCatalogue(page, '');
  });

  await test.step('Sidebar search box is visible', async () => {
    await expect(page.getByRole('textbox', { name: 'Search' })).toBeVisible();
  });

  await test.step('Sidebar shows Foundations and Components folders', async () => {
    await expect(page.getByRole('group', { name: 'Foundations', exact: true })).toBeVisible();
    await expect(page.getByRole('group', { name: 'Components', exact: true })).toBeVisible();
  });

  await test.step('Sidebar shows all 28 Sf components', async () => {
    for (const name of COMPONENTS) {
      await expect(page.getByRole('group', { name, exact: true })).toBeVisible();
    }
  });

  await test.step('No console errors were logged', async () => {
    expect(errors).toEqual([]);
  });
});

for (const name of COMPONENTS) {
  test(`first use case renders: ${name}`, async ({ page }) => {
    const errors = trackErrors(page);
    const { path: usePath, rendered } = FIRST_USE_CASES[name];

    await test.step(`Open ${usePath}`, async () => {
      await openCatalogue(page, `path=${usePath}`);
    });

    await test.step('The component renders in the preview (no Flutter error screen)', async () => {
      await expect(rendered(page).first()).toBeAttached();
      // The welcome page would show if the path did not resolve.
      await expect(page.getByText('Welcome to Widgetbook')).toHaveCount(0);
    });

    await test.step('No console or page errors', async () => {
      expect(errors).toEqual([]);
    });
  });
}

test('status overview shows the five order statuses', async ({ page }) => {
  const errors = trackErrors(page);

  await test.step('Open Foundations / Status Overview', async () => {
    await openCatalogue(page, 'path=foundations/status-overview/all-statuses');
  });

  await test.step('All five status labels are present', async () => {
    for (const label of STATUSES) {
      await expect(page.getByText(`Order status: ${label}`).first()).toBeAttached();
    }
  });

  await test.step('No console errors', async () => {
    expect(errors).toEqual([]);
  });
});

test('dark theme and 1.3x text scale apply without errors; save screenshots', async ({ page }) => {
  const errors = trackErrors(page);
  const target = 'path=components/sf-order-card/ready';
  const variants = [
    { file: 'order-card-light.png', query: target },
    { file: 'order-card-dark.png', query: `${target}&theme={name:Dark}` },
    { file: 'order-card-scale-1.3.png', query: `${target}&text-scale={factor:1.3}` },
    { file: 'order-card-dark-scale-1.3.png', query: `${target}&theme={name:Dark}&text-scale={factor:1.3}` },
    { file: 'order-card-scale-2.0.png', query: `${target}&text-scale={factor:2.0}` },
    { file: 'order-card-dark-scale-2.0.png', query: `${target}&theme={name:Dark}&text-scale={factor:2.0}` },
  ];

  for (const v of variants) {
    await test.step(`Open ${v.file} and capture screenshot`, async () => {
      // Fresh document per variant so addon state comes only from the URL.
      await page.goto('about:blank');
      await openCatalogue(page, v.query);
      await expect(page.getByText('Welcome to Widgetbook')).toHaveCount(0);
      // Canvas paint has no semantic signal; wait until two frames are identical.
      let prev = '';
      await expect
        .poll(
          async () => {
            const cur = (await page.screenshot()).toString('base64');
            const same = cur === prev;
            prev = cur;
            return same;
          },
          { timeout: 20_000, intervals: [500] },
        )
        .toBe(true);
      await page.screenshot({ path: path.join(SHOTS, v.file) });
    });
  }

  await test.step('Colors swatches in dark at 1.3x', async () => {
    await page.goto('about:blank');
    await openCatalogue(page, 'path=foundations/colors/swatches&theme={name:Dark}&text-scale={factor:1.3}');
    await expect(page.getByText('Welcome to Widgetbook')).toHaveCount(0);
    await expect(page).toHaveURL(/theme/);
    await page.screenshot({ path: path.join(SHOTS, 'colors-dark-scale-1.3.png') });
  });

  await test.step('No console errors', async () => {
    expect(errors).toEqual([]);
  });
});
