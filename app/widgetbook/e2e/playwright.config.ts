import { defineConfig } from '@playwright/test';

const PORT = Number(process.env.WB_PORT ?? 8099);

export default defineConfig({
  testDir: './tests',
  timeout: 120_000,
  expect: { timeout: 30_000 },
  fullyParallel: true,
  workers: 1,
  retries: 0,
  reporter: [['list'], ['html', { open: 'never' }]],
  use: {
    baseURL: `http://localhost:${PORT}`,
    viewport: { width: 1280, height: 800 },
    trace: 'retain-on-failure',
  },
  webServer: {
    // Serves the release build. Build first if missing:
    //   cd app/widgetbook && flutter build web --release
    command: `python -m http.server ${PORT} --directory ../build/web`,
    url: `http://localhost:${PORT}/`,
    reuseExistingServer: true,
    timeout: 30_000,
  },
});
