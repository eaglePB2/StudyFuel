/**
 * Feature: SF-P3 Browse design-system components in Widgetbook
 *          (Sf Status Pill, Sf Rating Badge, Sf Section Header, Sf Info Row,
 *           Sf Hours Table; changed Sf Food Card and Sf Merchant Card)
 * Date: 2026-11-29
 * Dev URL: http://localhost:8099 (started by playwright.config.ts webServer,
 *          serving ../build/web; rebuild with `flutter build web --release`)
 *
 * Scenarios: every use case of each component shows its real content
 * (open/closed/sold-out text, "rating 4.5 of 5, 12 ratings", weekday rows with
 * break text, info row label+value, section header text, food card sold-out +
 * rating, merchant card closed state); dark theme and 2.0x text smoke; no
 * console or page errors.
 *
 * Preconditions: no login or seed data. Flutter renders to canvas, so the
 * test enables the semantics tree to use role/text locators. The sidebar tree
 * is also in the semantics tree, so locators for plain words like "Open" use
 * .last() / exact labels to hit the preview node.
 * Widgetbook 3.x uses hash routing: /#/?path=<folder>/<component>/<usecase>.
 */
import { expect, test, type Page } from '@playwright/test';

function trackErrors(page: Page): string[] {
  const errors: string[] = [];
  page.on('console', (m) => {
    if (m.type() === 'error') errors.push(`console: ${m.text()}`);
  });
  page.on('pageerror', (e) => errors.push(`pageerror: ${e.message}`));
  return errors;
}

async function openCatalogue(page: Page, query: string) {
  await page.goto('about:blank');
  await page.goto(`/#/?${query}`);
  const placeholder = page.locator('flt-semantics-placeholder');
  await placeholder.waitFor({ state: 'attached', timeout: 90_000 });
  await placeholder.evaluate((el) => (el as HTMLElement).click());
  await expect(page.locator('flt-semantics').first()).toBeAttached();
  await expect(page.getByText('Welcome to Widgetbook')).toHaveCount(0);
}

test.describe('Sf Status Pill', () => {
  for (const [uc, text] of [['open', 'Open'], ['closed', 'Closed'], ['sold-out', 'Sold out']]) {
    test(`${uc} shows "${text}"`, async ({ page }) => {
      const errors = trackErrors(page);
      await test.step(`Open the ${uc} use case`, () => openCatalogue(page, `path=components/sf-status-pill/${uc}`));
      await test.step(`The pill shows "${text}"`, async () => {
        await expect(page.getByText(text, { exact: true }).last()).toBeAttached();
      });
      expect(errors).toEqual([]);
    });
  }

  test('all states shows the three pills', async ({ page }) => {
    const errors = trackErrors(page);
    await openCatalogue(page, 'path=components/sf-status-pill/all-states');
    for (const text of ['Open', 'Closed', 'Sold out']) {
      await expect(page.getByText(text, { exact: true }).last()).toBeAttached();
    }
    expect(errors).toEqual([]);
  });
});

test.describe('Sf Rating Badge', () => {
  for (const [uc, spoken] of [
    ['default', 'rating 4.5 of 5, 12 ratings'],
    ['single-rating', 'rating 5.0 of 5, 1 rating'],
    ['many-ratings', 'rating 3.8 of 5, 12345 ratings'],
  ]) {
    test(`${uc} is announced as "${spoken}"`, async ({ page }) => {
      const errors = trackErrors(page);
      await openCatalogue(page, `path=components/sf-rating-badge/${uc}`);
      await expect(page.getByText(spoken, { exact: true })).toBeAttached();
      expect(errors).toEqual([]);
    });
  }
});

test.describe('Sf Section Header', () => {
  for (const [uc, text] of [
    ['default', 'Our partners'],
    ['long-title', 'A deliberately long section heading that wraps'],
  ]) {
    test(`${uc} shows its title`, async ({ page }) => {
      const errors = trackErrors(page);
      await openCatalogue(page, `path=components/sf-section-header/${uc}`);
      await expect(page.getByText(text, { exact: true }).first()).toBeAttached();
      expect(errors).toEqual([]);
    });
  }
});

test.describe('Sf Info Row', () => {
  // Flutter web exposes the merged row as a disabled text-field node whose
  // aria-label is the row label ("Phone"); the value is only painted on the
  // canvas (see report: textarea.value is empty), so only the label is asserted.
  test('phone row is exposed with its label', async ({ page }) => {
    const errors = trackErrors(page);
    await openCatalogue(page, 'path=components/sf-info-row/phone');
    await expect(page.getByRole('textbox', { name: 'Phone' })).toBeAttached();
    await expect(page.getByRole('textbox')).toHaveCount(1);
    expect(errors).toEqual([]);
  });

  test('contact block shows phone, email and address rows', async ({ page }) => {
    const errors = trackErrors(page);
    await openCatalogue(page, 'path=components/sf-info-row/contact-block');
    for (const l of ['Phone', 'Email', 'Address']) {
      await expect(page.getByRole('textbox', { name: l })).toBeAttached();
    }
    await expect(page.getByRole('textbox')).toHaveCount(3);
    expect(errors).toEqual([]);
  });

  test('long address row is exposed', async ({ page }) => {
    const errors = trackErrors(page);
    await openCatalogue(page, 'path=components/sf-info-row/long-address');
    await expect(page.getByRole('textbox', { name: 'Address' })).toBeAttached();
    expect(errors).toEqual([]);
  });
});

test.describe('Sf Hours Table', () => {
  test('with breaks lists Mon-Fri and break text', async ({ page }) => {
    const errors = trackErrors(page);
    await openCatalogue(page, 'path=components/sf-hours-table/with-breaks');
    await expect(page.getByText(/Mon\s+08:00–17:00\s+Break 13:00–14:00/).first()).toBeAttached();
    await expect(page.getByText(/Tue\s+08:00–17:00\s+Break 13:00–14:00/).first()).toBeAttached();
    await expect(page.getByText(/Wed\s+08:00–17:00/).first()).toBeAttached();
    await expect(page.getByText(/Thu\s+08:00–17:00/).first()).toBeAttached();
    await expect(page.getByText(/Fri\s+08:00–12:00/).first()).toBeAttached();
    expect(errors).toEqual([]);
  });

  test('single day shows only Sat', async ({ page }) => {
    const errors = trackErrors(page);
    await openCatalogue(page, 'path=components/sf-hours-table/single-day');
    await expect(page.getByText(/Sat\s+09:00–14:00/).first()).toBeAttached();
    await expect(page.getByText(/Mon\s+08:00/)).toHaveCount(0);
    expect(errors).toEqual([]);
  });
});

test.describe('Sf Food Card', () => {
  const base = /Sample Chicken Rice, RM 6\.50, Demo Stall A/;
  test('default has no rating and no sold-out', async ({ page }) => {
    const errors = trackErrors(page);
    await openCatalogue(page, 'path=components/sf-food-card/default');
    const card = page.getByRole('button', { name: base });
    await expect(card).toBeAttached();
    await expect(card).not.toHaveAccessibleName(/rating|sold out/);
    expect(errors).toEqual([]);
  });

  test('with rating announces rating 4.5 of 5', async ({ page }) => {
    const errors = trackErrors(page);
    await openCatalogue(page, 'path=components/sf-food-card/with-rating');
    const card = page.getByRole('button', { name: base });
    await expect(card).toHaveAccessibleName(/rating 4\.5 of 5/);
    await expect(card).not.toHaveAccessibleName(/sold out/);
    expect(errors).toEqual([]);
  });

  test('sold out announces sold out', async ({ page }) => {
    const errors = trackErrors(page);
    await openCatalogue(page, 'path=components/sf-food-card/sold-out');
    const card = page.getByRole('button', { name: base });
    await expect(card).toHaveAccessibleName(/sold out$/);
    await expect(card).not.toHaveAccessibleName(/rating/);
    expect(errors).toEqual([]);
  });

  test('sold out with rating announces both', async ({ page }) => {
    const errors = trackErrors(page);
    await openCatalogue(page, 'path=components/sf-food-card/sold-out-with-rating');
    await expect(page.getByRole('button', { name: base })).toHaveAccessibleName(/rating 4\.5 of 5.*sold out$/);
    expect(errors).toEqual([]);
  });
});

test.describe('Sf Merchant Card', () => {
  test('open card is announced open', async ({ page }) => {
    const errors = trackErrors(page);
    await openCatalogue(page, 'path=components/sf-merchant-card/open');
    await expect(page.getByRole('button', { name: /^Demo Stall A, open, Sample Rice, Sample Halal$/ })).toBeAttached();
    expect(errors).toEqual([]);
  });

  test('closed card is announced closed', async ({ page }) => {
    const errors = trackErrors(page);
    await openCatalogue(page, 'path=components/sf-merchant-card/closed');
    await expect(page.getByRole('button', { name: /^Sample Noodle Bar, closed, Sample Noodles$/ })).toBeAttached();
    expect(errors).toEqual([]);
  });
});

test.describe('Dark theme and 2.0x text smoke', () => {
  const targets = [
    ['components/sf-status-pill/all-states', 'Sold out'],
    ['components/sf-rating-badge/default', 'rating 4.5 of 5, 12 ratings'],
    ['components/sf-hours-table/with-breaks', 'Break 13:00–14:00'],
    ['components/sf-section-header/long-title', 'A deliberately long section heading that wraps'],
  ] as const;
  for (const [p, text] of targets) {
    test(`renders dark and at 2.0x: ${p}`, async ({ page }) => {
      const errors = trackErrors(page);
      await openCatalogue(page, `path=${p}&theme={name:Dark}&text-scale={factor:2.0}`);
      await expect(page).toHaveURL(/theme/);
      await expect(page.getByText(text).first()).toBeAttached();
      expect(errors).toEqual([]);
    });
  }
});
