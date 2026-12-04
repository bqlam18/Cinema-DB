import { defineConfig, devices } from '@playwright/test'

const baseURL = 'http://127.0.0.1:5176'

export default defineConfig({
  testDir: 'tests/e2e',
  fullyParallel: true,
  workers: 2,
  reporter: 'list',
  use: {
    ...devices['Desktop Chrome'],
    baseURL,
    locale: 'vi-VN',
    timezoneId: 'Asia/Ho_Chi_Minh',
    channel: process.env.CINEL09_BROWSER_CHANNEL || undefined,
    trace: 'retain-on-failure',
  },
  webServer: {
    command: 'npm run dev -- --port 5176 --strictPort',
    url: baseURL,
    env: { VITE_DATA_MODE: 'mock' },
    timeout: 30_000,
  },
})
