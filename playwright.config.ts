import { defineConfig, devices } from "@playwright/test";

// E2E for the built web shell. Assumes `make build-web` has produced www/app.js;
// the config serves www/ and drives Chromium.
export default defineConfig({
	testDir: "test/e2e",
	timeout: 30_000,
	fullyParallel: true,
	reporter: [["list"]],
	use: {
		baseURL: "http://localhost:8177",
		trace: "off",
	},
	projects: [{ name: "chromium", use: { ...devices["Desktop Chrome"] } }],
	webServer: {
		command: "node scripts/serve.js 8177 www",
		url: "http://localhost:8177",
		reuseExistingServer: true,
		timeout: 10_000,
	},
});
