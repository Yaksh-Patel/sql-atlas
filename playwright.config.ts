import { defineConfig, devices } from '@playwright/test';

// End-to-end tests against the production build, served under the same base path as
// github.io. By default (and on CI) only the installed Google Chrome runs, so no browser
// download is needed. `npm run test:e2e:browsers` also runs Firefox and WebKit (Safari's engine);
// they need a one-off `npx playwright install firefox webkit` (chunk 11).
const BASE = '/sql-atlas';
const PORT = 4173;
const viewport = { width: 1280, height: 860 };
const allBrowsers = process.env.E2E_BROWSERS === 'all';

export default defineConfig({
	testDir: 'e2e',
	fullyParallel: true,
	forbidOnly: !!process.env.CI,
	retries: process.env.CI ? 1 : 0,
	reporter: process.env.CI ? 'github' : 'list',
	use: {
		baseURL: `http://localhost:${PORT}${BASE}/`,
		trace: 'retain-on-failure'
	},
	projects: [
		{ name: 'chrome', use: { ...devices['Desktop Chrome'], channel: 'chrome', viewport } },
		...(allBrowsers
			? [
					{
						name: 'firefox',
						use: {
							...devices['Desktop Firefox'],
							viewport,
							// Tab to every control, as with macOS "Keyboard navigation" on (Firefox on a Mac
							// otherwise only tabs between text fields).
							launchOptions: { firefoxUserPrefs: { 'accessibility.tabfocus': 7 } }
						}
					},
					{ name: 'webkit', use: { ...devices['Desktop Safari'], viewport } }
				]
			: [])
	],
	// CI builds the site once (BASE_PATH=/sql-atlas) and hands build/ and .svelte-kit/output (what
	// `vite preview` serves) to every e2e shard, so E2E_PREBUILT=1 skips the build here.
	webServer: {
		command: `${process.env.E2E_PREBUILT ? '' : 'npm run build:site && '}npx vite preview --port ${PORT} --strictPort`,
		env: { BASE_PATH: BASE },
		url: `http://localhost:${PORT}${BASE}/`,
		reuseExistingServer: !process.env.CI,
		timeout: 120_000
	}
});
