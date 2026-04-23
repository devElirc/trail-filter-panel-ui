import { defineConfig, devices } from "@playwright/test";

const appDir = process.env.APP_DIR || "/app";

export default defineConfig({
  testDir: "./e2e",
  fullyParallel: false,
  forbidOnly: true,
  retries: 1,
  workers: 1,
  reporter: "list",
  use: {
    baseURL: "http://localhost:3000",
    trace: "off",
  },
  projects: [{ name: "chromium", use: { ...devices["Desktop Chrome"] } }],
  webServer: {
    command: `npx serve ${appDir} -p 3000`,
    url: "http://localhost:3000",
    reuseExistingServer: false,
    timeout: 30_000,
  },
});
