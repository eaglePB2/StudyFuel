/**
 * Feature: Auth design-system components in Widgetbook (Sf Code Input,
 *          Sf Inline Banner, Sf Form Scaffold)
 * Date: 2026-11-28
 * Dev URL: http://localhost:8099 (started by playwright.config.ts webServer,
 *          serving ../build/web; rebuild with `flutter build web --release`)
 *
 * Scenarios:
 *  1. SfCodeInput: typing 6 digits updates the semantics label (0 -> 6 of 6),
 *     non-digits are filtered; Error use case shows its error text.
 *  2. SfInlineBanner: error / success / info use cases render their message;
 *     the banner is exposed as a live region.
 *  3. SfFormScaffold: primary action is visible within the viewport at mobile
 *     360x800 and at text scale 2.0; no console errors.
 *  4. Dark theme renders all three components without errors.
 *
 * Preconditions: no login or seed data. Flutter renders to canvas, so the
 * test enables the accessibility (semantics) tree to use role/text locators.
 * Widgetbook 3.x uses hash routing: /#/?path=<folder>/<component>/<usecase>.
 */
import { expect, test, type Page } from '@playwright/test';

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
  await expect(page.getByText('Welcome to Widgetbook')).toHaveCount(0);
}

const BANNERS = [
  { useCase: 'error', text: 'Wrong email or password. Please try again.' },
  { useCase: 'success', text: 'Password updated. Log in.' },
  { useCase: 'info', text: 'If an account exists, we sent a code to your email.' },
];

test.describe('Sf Code Input', () => {
  test('typing 6 digits fills the code and filters non-digits', async ({ page }) => {
    const errors = trackErrors(page);
    await test.step('Open the Empty use case (semantics still off: real pointer path)', async () => {
      await page.goto('/#/?path=components/sf-code-input/empty');
      await page.locator('flt-semantics-placeholder').waitFor({ state: 'attached', timeout: 90_000 });
    });
    await test.step('Click the code field on the canvas until the editing input has focus', async () => {
      // Raw pointer path (semantics off); the next test covers the semantics textbox.
      // Field centre at the default 1280x800 viewport: (644, 416).
      await expect
        .poll(
          async () => {
            await page.mouse.click(644, 416);
            return page.evaluate(() => document.activeElement?.className ?? '');
          },
          { timeout: 30_000, intervals: [500] },
        )
        .toContain('transparentTextEditing');
    });
    await test.step('Type letters (ignored), then 6 digits and 2 extra digits via keyboard', async () => {
      await page.keyboard.type('ab', { delay: 30 });
      await page.keyboard.type('483920', { delay: 30 });
      await page.keyboard.type('77', { delay: 30 });
    });
    await test.step('Enable accessibility and read the entered state', async () => {
      const placeholder = page.locator('flt-semantics-placeholder');
      await placeholder.evaluate((el) => (el as HTMLElement).click());
      // 6 of 6: letters filtered out, extra digits cut by the length limit.
      await expect(
        page.getByRole('textbox', { name: 'Verification code, 6 of 6 digits' }),
      ).toBeAttached();
    });
    await test.step('No console errors', async () => {
      expect(errors).toEqual([]);
    });
  });

  test('typing via the accessibility textbox fills the code', async ({ page }) => {
    const errors = trackErrors(page);
    await test.step('Open Empty use case with semantics enabled', async () => {
      await openCatalogue(page, 'path=components/sf-code-input/empty');
    });
    const field = page.getByRole('textbox', { name: /Verification code, 0 of 6 digits/ });
    await test.step('The real text field is enabled and focusable in the semantics tree', async () => {
      await expect(field).toBeAttached();
      await expect(field).toBeEnabled();
    });
    await test.step('Focus the field and type letters (ignored) then 8 digits (capped at 6)', async () => {
      await field.focus();
      await page.keyboard.type('ab', { delay: 30 });
      await page.keyboard.type('48392077', { delay: 30 });
    });
    await test.step('Label reports 6 of 6 digits', async () => {
      await expect(
        page.getByRole('textbox', { name: 'Verification code, 6 of 6 digits' }),
      ).toBeAttached();
    });
    await test.step('No console errors', async () => {
      expect(errors).toEqual([]);
    });
  });

  test('preset use cases show their entered state', async ({ page }) => {
    const errors = trackErrors(page);
    const cases = [
      { useCase: 'partly-filled', label: 'Verification code, 2 of 6 digits' },
      { useCase: 'filled', label: 'Verification code, 6 of 6 digits' },
      { useCase: 'disabled', label: 'Verification code, 3 of 6 digits' },
    ];
    for (const c of cases) {
      await test.step(`Open ${c.useCase}`, async () => {
        await page.goto('about:blank');
        await openCatalogue(page, `path=components/sf-code-input/${c.useCase}`);
        await expect(page.getByRole('textbox', { name: c.label })).toBeAttached();
      });
    }
    await test.step('No console errors', async () => {
      expect(errors).toEqual([]);
    });
  });

  test('error use case shows its error text', async ({ page }) => {
    const errors = trackErrors(page);
    await test.step('Open the Error use case', async () => {
      await openCatalogue(page, 'path=components/sf-code-input/error');
    });
    await test.step('Error message and filled code are exposed', async () => {
      await expect(
        page.getByText('That code is not right. Check it and try again.').first(),
      ).toBeAttached();
      await expect(
        page.getByRole('textbox', { name: 'Verification code, 6 of 6 digits' }),
      ).toBeAttached();
    });
    await test.step('No console errors', async () => {
      expect(errors).toEqual([]);
    });
  });
});

test.describe('Sf Inline Banner', () => {
  for (const b of BANNERS) {
    test(`${b.useCase} variant renders its message`, async ({ page }) => {
      const errors = trackErrors(page);
      await test.step(`Open the ${b.useCase} use case`, async () => {
        await openCatalogue(page, `path=components/sf-inline-banner/${b.useCase}`);
      });
      await test.step('Message text is exposed', async () => {
        await expect(page.getByText(b.text).first()).toBeAttached();
      });
      await test.step('Banner is its own semantics container (group) holding the message', async () => {
        // liveRegion + container: Flutter web exposes the container as a group;
        // the announcement itself is not observable as an aria-live attribute.
        await expect(page.getByRole('group').filter({ hasText: b.text }).first()).toBeAttached();
      });
      await test.step('Icon is decorative: not exposed as its own node', async () => {
        await expect(page.getByRole('img')).toHaveCount(0);
      });
      await test.step('No console errors', async () => {
        expect(errors).toEqual([]);
      });
    });
  }

  test('long text variant renders at text scale 2.0', async ({ page }) => {
    const errors = trackErrors(page);
    await test.step('Open Long Text at 2.0x', async () => {
      await openCatalogue(page, 'path=components/sf-inline-banner/long-text&text-scale={factor:2.0}');
    });
    await test.step('Message is exposed', async () => {
      await expect(page.getByText(/Too many attempts\. Please wait 42 seconds/).first()).toBeAttached();
    });
    await test.step('No console errors', async () => {
      expect(errors).toEqual([]);
    });
  });
});

test.describe('Sf Form Scaffold', () => {
  test.use({ viewport: { width: 360, height: 800 } });

  const scales = [
    { name: 'default scale', query: '' },
    { name: 'text scale 2.0', query: '&text-scale={factor:2.0}' },
  ];

  for (const s of scales) {
    for (const useCase of ['default', 'long-form-scrolls']) {
      test(`primary action visible at 360x800, ${s.name}: ${useCase}`, async ({ page }) => {
        const errors = trackErrors(page);
        await test.step(`Open ${useCase} ${s.name}`, async () => {
          await openCatalogue(page, `path=components/sf-form-scaffold/${useCase}${s.query}`);
        });
        const primary = page.getByRole('button', { name: 'Log in' }).first();
        await test.step('Primary action exists', async () => {
          await expect(primary).toBeAttached();
        });
        if (useCase === 'long-form-scrolls') {
          await test.step('Actions scroll with content: scroll the form until the action is in the viewport', async () => {
            await expect
              .poll(
                async () => {
                  await page.mouse.move(180, 400);
                  await page.mouse.wheel(0, 300);
                  return primary.evaluate((el) => {
                    const r = el.getBoundingClientRect();
                    return r.height > 0 && r.top >= 0 && r.bottom <= window.innerHeight;
                  });
                },
                { timeout: 20_000, intervals: [300] },
              )
              .toBe(true);
          });
        } else {
          await test.step('Primary action is inside the viewport', async () => {
            await expect(primary).toBeInViewport();
          });
          await test.step('Primary action sits in the lower half (pinned at bottom)', async () => {
            const box = await primary.boundingBox();
            expect(box).not.toBeNull();
            expect(box!.y).toBeGreaterThan(400);
            expect(box!.y + box!.height).toBeLessThanOrEqual(800);
          });
        }
        await test.step('No console errors', async () => {
          expect(errors).toEqual([]);
        });
      });
    }
  }

  test('error banner appears above the form', async ({ page }) => {
    const errors = trackErrors(page);
    await test.step('Open Error Banner', async () => {
      await openCatalogue(page, 'path=components/sf-form-scaffold/error-banner');
    });
    await test.step('Banner text and primary action are present', async () => {
      await expect(page.getByText('Wrong email or password. Please try again.').first()).toBeAttached();
      await expect(page.getByRole('button', { name: 'Log in' }).first()).toBeAttached();
    });
    await test.step('No console errors', async () => {
      expect(errors).toEqual([]);
    });
  });
});

test('dark theme renders the three components without errors', async ({ page }) => {
  const errors = trackErrors(page);
  const targets = [
    { path: 'components/sf-code-input/filled', check: () => page.getByRole('textbox', { name: 'Verification code, 6 of 6 digits' }) },
    { path: 'components/sf-inline-banner/error', check: () => page.getByText('Wrong email or password. Please try again.') },
    { path: 'components/sf-form-scaffold/default', check: () => page.getByRole('button', { name: 'Log in' }) },
  ];
  for (const t of targets) {
    await test.step(`Open ${t.path} in Dark theme`, async () => {
      await page.goto('about:blank');
      await openCatalogue(page, `path=${t.path}&theme={name:Dark}`);
      await expect(page).toHaveURL(/theme/);
      await expect(t.check().first()).toBeAttached();
    });
  }
  await test.step('No console errors', async () => {
    expect(errors).toEqual([]);
  });
});
