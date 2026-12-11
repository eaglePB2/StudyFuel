import { defineConfig, devices } from '@playwright/test';

// Admin demo footage S15-S17 (docs/demo/footage.md). Video is recorded by the spec itself
// (recordVideo on its own context), so the config only fixes the viewport and the base URL.
export default defineConfig({
  testDir: '.',
  testMatch: '*.spec.ts',
  workers: 1,
  retries: 0,
  timeout: 120_000,
  reporter: [['list']],
  use: {
    baseURL: process.env.ADMIN_BASE_URL ?? 'http://localhost:8106',
    viewport: { width: 1920, height: 1080 },
  },
  projects: [{ name: 'chromium', use: { ...devices['Desktop Chrome'], viewport: { width: 1920, height: 1080 } } }],
});
