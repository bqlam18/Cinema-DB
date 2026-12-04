import { existsSync } from 'node:fs'
import { loadEnvFile } from 'node:process'
import { defineConfig, devices } from '@playwright/test'

if (!process.env.CINEMA_ADMIN_PASSWORD && existsSync('../backend/.env')) loadEnvFile('../backend/.env')

export default defineConfig({
  testDir: 'tests/live',
  workers: 1,
  reporter: 'list',
  use: {
    ...devices['Desktop Chrome'],
    baseURL: process.env.CINEL09_WEB_URL || 'http://127.0.0.1:8000',
    locale: 'vi-VN',
    timezoneId: 'Asia/Ho_Chi_Minh',
    channel: process.env.CINEL09_BROWSER_CHANNEL || undefined,
    viewport: { width: 1440, height: 900 },
    trace: 'off',
  },
})
