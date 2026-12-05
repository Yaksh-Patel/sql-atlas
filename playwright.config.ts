import { defineConfig } from '@playwright/test';

// End-to-end tests against the production build, served under the same base path as
// github.io. Uses the installed Google Chrome (channel 'chrome'), so no browser download is
// needed locally or on GitHub's runners. Firefox and WebKit come in chunk 11.
const BASE = '/sql-atlas';
const PORT = 4173;

export default defineConfig({
	testDir: 'e2e',
	fullyParallel: true,
	forbidOnly: !!process.env.CI,
	retries: process.env.CI ? 1 : 0,
	reporter: process.env.CI ? 'github' : 'list',
	use: {
		baseURL: `http://localhost:${PORT}${BASE}/`,
		channel: 'chrome',
		viewport: { width: 1280, height: 860 },
		trace: 'retain-on-failure'
	},
	webServer: {
		command: `npm run build:site && npx vite preview --port ${PORT} --strictPort`,
		env: { BASE_PATH: BASE },
		url: `http://localhost:${PORT}${BASE}/`,
		reuseExistingServer: !process.env.CI,
		timeout: 120_000
	}
});
