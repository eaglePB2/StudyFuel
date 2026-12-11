import { defineConfig, devices } from '@playwright/test';

export default defineConfig({
  testDir: '.',
  testMatch: '*.spec.ts',
  fullyParallel: false,
  workers: 1,
  retries: 0,
  // Slow or shared stacks: E2E_EXPECT_TIMEOUT / E2E_TEST_TIMEOUT (ms) raise the limits; defaults unchanged.
  timeout: Number(process.env.E2E_TEST_TIMEOUT ?? 90_000),
  expect: { timeout: Number(process.env.E2E_EXPECT_TIMEOUT ?? 10_000) },
  reporter: [['list'], ['html', { open: 'never' }]],
  use: {
    baseURL: process.env.ADMIN_BASE_URL ?? 'http://localhost:8101',
    viewport: { width: 1280, height: 800 },
    trace: 'retain-on-failure',
  },
  projects: [{ name: 'chromium', use: { ...devices['Desktop Chrome'], viewport: { width: 1280, height: 800 } } }],
});
