// Chunk 20: the engine recovers from the failures a runaway query doesn't cover: a worker that
// crashes, a damaged cached data directory, and a failed download (engine/client.svelte.ts).
import { readFileSync } from 'node:fs';
import { expect, test, type Page } from '@playwright/test';
import type { CompiledProblem } from '../src/lib/problems/types';

const SLUG = 'delivered-revenue-by-payment-method';
const problem = JSON.parse(readFileSync(`static/data/problems/${SLUG}.json`, 'utf8')) as CompiledProblem;
const CACHE = 'sql-atlas:v1:engine';

const ENGINE_READY_MS = 60_000;
test.describe.configure({ timeout: 90_000 });

const engine = (page: Page) => page.locator('[data-engine]');
const output = (page: Page) => page.locator('.out');

async function open(page: Page) {
	await page.goto(`problems/${SLUG}/`);
	await expect(page.locator('.cm-content')).toBeVisible();
}

async function waitReady(page: Page) {
	await expect(engine(page)).toHaveAttribute('data-engine', 'ready', { timeout: ENGINE_READY_MS });
}

/** Runs the reference solution and expects it to match the example. */
async function runReference(page: Page) {
	await page.locator('.cm-content').focus();
	await page.keyboard.press('ControlOrMeta+a');
	await page.keyboard.insertText(problem.solution);
	await page.keyboard.press('ControlOrMeta+Enter');
	await expect(output(page).locator('[data-match]')).toHaveAttribute('data-match', 'true', {
		timeout: ENGINE_READY_MS
	});
}

/** Byte sizes of the cached data directories. */
const cachedSizes = (page: Page) =>
	page.evaluate(async (name) => {
		const cache = await caches.open(name);
		return Promise.all(
			(await cache.keys()).map(async (r) => (await (await cache.match(r))!.arrayBuffer()).byteLength)
		);
	}, CACHE);

test('a worker that crashes is replaced from the data directory, and the next run works', async ({ page }) => {
	await open(page);
	await waitReady(page);
	await expect(engine(page)).toHaveAttribute('data-boot', 'initdb');
	const worker = page.workers().find((w) => /worker/.test(w.url()));
	expect(worker, 'the engine worker').toBeDefined();
	// An uncaught error inside the worker: the page sees an `error` event, as for a real crash.
	await worker!.evaluate(() => {
		setTimeout(() => {
			throw new Error('simulated crash');
		});
	});
	await expect(engine(page)).toHaveAttribute('data-boot', 'restart', { timeout: ENGINE_READY_MS });
	await waitReady(page);
	await runReference(page);
});

test('a damaged cached data directory is dropped, and the engine starts fresh', async ({ page }) => {
	test.skip(test.info().project.name === 'webkit', "Playwright's WebKit doesn't keep Cache Storage across reloads");
	await open(page);
	await waitReady(page);
	await expect.poll(() => cachedSizes(page)).toHaveLength(1);
	// Overwrite the dump with bytes that only look like gzip.
	await page.evaluate(async (name) => {
		const cache = await caches.open(name);
		const [key] = await cache.keys();
		const junk = new Uint8Array([0x1f, 0x8b, 8, 0, 1, 2, 3, 4, 5, 6, 7, 8]);
		await cache.put(key, new Response(junk, { headers: { 'content-type': 'application/x-gzip' } }));
	}, CACHE);
	expect(await cachedSizes(page)).toEqual([12]);

	await page.reload();
	await waitReady(page);
	await expect(engine(page)).toHaveAttribute('data-boot', 'initdb');
	await runReference(page);
	// The fresh boot stores a good dump in place of the junk.
	await expect.poll(() => cachedSizes(page)).toEqual([expect.any(Number)]);
	await expect.poll(async () => (await cachedSizes(page))[0]).toBeGreaterThan(100_000);
});

/** The engine's three downloads: pglite.wasm, pglite.data and initdb.wasm. */
const ENGINE_FILES = /\/(pglite|initdb)[.-][^/]*\.(wasm|data)$/;

test('a failed engine download says so, and the next Run downloads it again', async ({ page }) => {
	let failing = true;
	await page.route(ENGINE_FILES, (route) =>
		failing ? route.fulfill({ status: 503, body: 'unavailable' }) : route.continue()
	);
	await open(page);
	await expect(engine(page)).toHaveAttribute('data-engine', 'failed', { timeout: ENGINE_READY_MS });
	await expect(engine(page)).toContainText('PostgreSQL failed to load');

	failing = false;
	await runReference(page);
	await expect(engine(page)).toHaveAttribute('data-engine', 'ready');
});

// Found in chunk 20, fixed in 21b: when only one of the three files failed, the other two kept
// streaming and each chunk set the status back to "downloading", so the chip stuck at "Loading
// PostgreSQL 41%". Now the others are cancelled and report nothing more (downloadAssets in
// engine/client.svelte.ts), and the next Run downloads all three again.
test('when one engine file fails to download, the chip ends on "failed", and a Run recovers', async ({ page }) => {
	// pglite.wasm fails first; the other two are held until just after, so they would stream in
	// after the failure, as on a real network.
	let failing = true;
	let wasmFailed!: () => void;
	const failedFirst = new Promise<void>((resolve) => (wasmFailed = resolve));
	await page.route(/\/pglite[.-][^/]*\.wasm$/, async (route) => {
		if (!failing) return route.continue();
		await route.fulfill({ status: 503, body: 'unavailable' });
		wasmFailed();
	});
	await page.route(/\/(pglite[.-][^/]*\.data|initdb[.-][^/]*\.wasm)$/, async (route) => {
		if (!failing) return route.continue();
		await failedFirst;
		await new Promise((r) => setTimeout(r, 300));
		// The page may have cancelled the request already.
		await route.continue().catch(() => {});
	});
	/** Resolves once a request for `url` has ended, whether it finished or was cancelled. */
	const ended = (url: RegExp) =>
		new Promise<void>((resolve) => {
			const done = (r: { url(): string }) => url.test(r.url()) && resolve();
			page.on('requestfinished', done);
			page.on('requestfailed', done);
		});
	const others = [ended(/\/pglite[.-][^/]*\.data$/), ended(/\/initdb[.-][^/]*\.wasm$/)];
	await open(page);
	await Promise.all(others);
	await expect(engine(page)).toHaveAttribute('data-engine', 'failed', { timeout: 3_000 });
	await expect(engine(page)).toContainText('PostgreSQL failed to load');
	// Nothing comes in late to put it back to "Loading PostgreSQL N%".
	await page.waitForTimeout(500);
	await expect(engine(page)).toHaveAttribute('data-engine', 'failed');

	failing = false;
	await runReference(page);
	await expect(engine(page)).toHaveAttribute('data-engine', 'ready');
});
